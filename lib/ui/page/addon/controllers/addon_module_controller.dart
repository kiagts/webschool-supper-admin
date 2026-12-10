// ============================================================================
// KELOLA MATERI ADDON — simpan JSON per materi, import banyak, aset, terbitkan
// ============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../../model/marketplace/addon/addon_arena.dart';
import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';
import '../../../../model/marketplace/addon/addon_pack.dart';
import '../../../../model/marketplace/addon/addon_roadmap.dart';
import '../../../../reference/firebase_reference.dart';

class AddonModuleController extends GetxController {
  final AddonModel initialAddon;
  AddonModuleController({required AddonModel addon}) : initialAddon = addon;

  final dbRefs = Get.find<FirestoreReferences>();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  static const int inlineLimit = 700 * 1024; // JSON > ±700 KB disimpan di Storage (batas dokumen Firestore 1 MB)

  late final Rx<AddonModel> addon = initialAddon.obs;
  final modules = <AddonModuleModel>[].obs;
  final assets = <AddonAssetModel>[].obs;
  final releases = <AddonReleaseModel>[].obs;
  final isLoading = true.obs;
  final isBusy = false.obs;
  final busyText = ''.obs;

  StreamSubscription? _a, _m, _s, _r;

  String get addonId => initialAddon.id!;
  AddonEngineSpec? get engine => AddonEngines.of(addon.value.engine);
  Set<String> get assetPaths => assets.map((e) => e.path).toSet();
  int get activeCount => modules.where((m) => m.isActive).length;

  @override
  void onInit() {
    super.onInit();
    _a = dbRefs.addonRef.doc(addonId).snapshots().listen((d) {
      if (d.exists) addon.value = AddonModel.fromFirestore(d);
    });
    _syncBuiltin();
    // tanpa orderBy — semua diurutkan di aplikasi
    _m = dbRefs.addonModuleRef(addonId).snapshots().listen((s) {
      modules.assignAll(s.docs.map((d) => AddonModuleModel.fromFirestore(d)).toList()..sort((a, b) => a.order.compareTo(b.order)));
      isLoading.value = false;
    }, onError: (e) {
      debugPrint('modules: $e');
      isLoading.value = false;
    });
    _s = dbRefs.addonAssetRef(addonId).snapshots().listen((s) => assets.assignAll(s.docs.map((d) => AddonAssetModel.fromFirestore(d)).toList()..sort((a, b) => a.path.compareTo(b.path))));
    _r = dbRefs.addonReleaseRef(addonId).snapshots().listen((s) => releases.assignAll((s.docs.map((d) => AddonReleaseModel.fromFirestore(d)).toList()
          ..sort((a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(a.createdAt?.millisecondsSinceEpoch ?? 0)))
        .take(30)));
  }

  @override
  void onClose() {
    _a?.cancel();
    _m?.cancel();
    _s?.cancel();
    _r?.cancel();
    super.onClose();
  }

  Future<T> _busy<T>(String text, Future<T> Function() f) async {
    isBusy.value = true;
    busyText.value = text;
    try {
      return await f();
    } finally {
      isBusy.value = false;
      busyText.value = '';
    }
  }

  // --------------------------------------------------------------- materi bawaan (lab)
  List<AddonBuiltinItem> get builtinItems => engine?.builtinContents ?? const <AddonBuiltinItem>[];
  bool isBuiltinActive(String id) => !addon.value.disabledBuiltin.contains(id);
  int get builtinActiveCount => builtinItems.where((i) => isBuiltinActive(i.id)).length;

  /// Addon lab yang dibuat sebelum ada daftar materi bawaan → lengkapi "Isi Materi"-nya.
  Future<void> _syncBuiltin() async {
    final AddonModel a = initialAddon;
    if (!a.isBuiltin || builtinItems.isEmpty) return;
    final Set<String> ids = builtinItems.map((i) => i.id).toSet();
    if (a.contentIds.any(ids.contains)) return; // sudah tersinkron
    await _writeBuiltinFields(a.disabledBuiltin);
  }

  Future<void> _writeBuiltinFields(List<String> disabled) async {
    final AddonModel a = addon.value;
    await dbRefs.addonRef.doc(addonId).update({
      ...AddonEngines.contentFields(engine: engine, disabled: disabled, packageTitles: a.packagePreview, packageIds: a.packageIds),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  /// Tampilkan / sembunyikan satu materi bawaan di Skulhub (berlaku langsung, tanpa terbit ulang).
  Future<void> toggleBuiltin(String id, bool active) async {
    final List<String> d = List<String>.from(addon.value.disabledBuiltin);
    if (active) {
      d.remove(id);
    } else if (!d.contains(id)) {
      d.add(id);
    }
    await _writeBuiltinFields(d);
  }

  Future<void> toggleBuiltinCategory(String category, bool active) async {
    final Set<String> d = addon.value.disabledBuiltin.toSet();
    for (final AddonBuiltinItem i in builtinItems.where((i) => i.category == category)) {
      if (active) {
        d.remove(i.id);
      } else {
        d.add(i.id);
      }
    }
    await _writeBuiltinFields(d.toList());
  }

  Future<void> _markPending() => dbRefs.addonRef.doc(addonId).update({'pending_changes': true, 'updated_at': FieldValue.serverTimestamp()});

  // --------------------------------------------------------------- isi materi
  /// Ambil isi JSON materi (inline atau dari Storage).
  Future<Map<String, dynamic>> loadData(AddonModuleModel m) async {
    final Map<String, dynamic>? inline = m.data;
    if (inline != null) return inline;
    if ((m.dataPath ?? '').isEmpty) return <String, dynamic>{'type': m.type, 'id': m.id, 'title': m.title};
    final Uint8List? b = await _storage.ref(m.dataPath!).getData(20 * 1024 * 1024);
    if (b == null) throw Exception('File materi ${m.id} tidak ditemukan di Storage');
    return (jsonDecode(utf8.decode(b)) as Map).cast<String, dynamic>();
  }

  /// Simpan satu materi. [originalId] diisi saat mengedit (bila id berubah, dokumen lama dihapus).
  /// Mengembalikan daftar masalah; kosong / hanya peringatan = tersimpan.
  Future<List<AddonIssue>> saveModule(Map<String, dynamic> json, {String? originalId, String status = 'published'}) async {
    final List<AddonIssue> issues = AddonValidator.validateModule(addon.value.engine, json, knownAssets: assetPaths);
    if (AddonValidator.hasErrors(issues)) return issues;
    await _busy('Menyimpan materi…', () async {
      final String id = '${json['id']}'.trim();
      final AddonModuleModel? old = modules.firstWhereOrNull((m) => m.id == (originalId ?? id));
      await _writeModule(json, order: old?.order ?? _nextOrder(), status: old?.status ?? status);
      if (originalId != null && originalId != id) await dbRefs.addonModuleRef(addonId).doc(originalId).delete();
      await _markPending();
    });
    return issues;
  }

  int _nextOrder() => modules.isEmpty ? 0 : modules.map((m) => m.order).reduce((a, b) => a > b ? a : b) + 1;

  Future<void> _writeModule(Map<String, dynamic> json, {required int order, required String status, WriteBatch? batch}) async {
    final String id = '${json['id']}'.trim();
    final String text = jsonEncode(json);
    final int size = utf8.encode(text).length;
    String? dataPath;
    if (size > inlineLimit) {
      dataPath = 'addons/$addonId/modules/$id.json';
      await _storage.ref(dataPath).putData(Uint8List.fromList(utf8.encode(text)), SettableMetadata(contentType: 'application/json'));
    }
    final Map<String, dynamic> doc = {
      'id': id,
      'type': '${json['type'] ?? ''}',
      'title': '${json['title'] ?? id}',
      'order': order,
      'status': status,
      'data_json': dataPath == null ? text : null,
      'data_path': dataPath,
      'size': size,
      'summary': AddonValidator.summary(addon.value.engine, json),
      'chapter': '${json['chapter'] ?? ''}'.trim(),
      'updated_at': FieldValue.serverTimestamp(),
    };
    final DocumentReference ref = dbRefs.addonModuleRef(addonId).doc(id);
    if (batch != null) {
      batch.set(ref, doc, SetOptions(merge: true));
    } else {
      await ref.set(doc, SetOptions(merge: true));
    }
  }

  Future<void> toggleModule(AddonModuleModel m, bool active) async {
    await dbRefs.addonModuleRef(addonId).doc(m.id).update({'status': active ? 'published' : 'draft', 'updated_at': FieldValue.serverTimestamp()});
    await _markPending();
  }

  Future<void> deleteModule(AddonModuleModel m) async {
    await dbRefs.addonModuleRef(addonId).doc(m.id).delete();
    if ((m.dataPath ?? '').isNotEmpty) {
      try {
        await _storage.ref(m.dataPath!).delete();
      } catch (_) {}
    }
    await _markPending();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final List<AddonModuleModel> l = List<AddonModuleModel>.from(modules);
    final AddonModuleModel item = l.removeAt(oldIndex);
    l.insert(newIndex, item);
    modules.assignAll(l); // tampil langsung
    final WriteBatch b = FirebaseFirestore.instance.batch();
    for (int i = 0; i < l.length; i++) {
      if (l[i].order != i) b.update(dbRefs.addonModuleRef(addonId).doc(l[i].id), {'order': i});
    }
    await b.commit();
    await _markPending();
  }

  // --------------------------------------------------------------- arena
  bool get isArena => addon.value.engine == 'arena';
  AddonModuleModel? get arenaSettingsModule => modules.firstWhereOrNull((m) => m.type == 'arena_settings');
  int get arenaSetCount => modules.where((m) => m.type == 'arena_set').length;

  Future<Map<String, dynamic>> loadArenaSettings() async {
    final AddonModuleModel? m = arenaSettingsModule;
    if (m == null) return AddonArena.defaultSettings();
    return {...AddonArena.defaultSettings(), ...await loadData(m)};
  }

  Future<List<AddonIssue>> saveArenaSettings(Map<String, dynamic> s) {
    final AddonModuleModel? old = arenaSettingsModule;
    return saveModule({...s, 'type': 'arena_settings', 'id': old?.id ?? 'pengaturan', 'title': 'Pengaturan Arena'}, originalId: old?.id);
  }

  // --------------------------------------------------------------- bab (Paket Materi)
  bool get isPackage => addon.value.engine == 'roadmap';

  /// Bab berurutan (nomor bab = posisi di daftar ini + 1).
  List<AddonModuleModel> get chapters => modules.where((m) => m.isChapter).toList();

  /// Materi di dalam satu bab, berurutan.
  List<AddonModuleModel> materiOf(String chapterId) => modules.where((m) => !m.isChapter && m.chapter == chapterId).toList();

  /// Materi tingkat paket (tanpa bab / bab tidak ditemukan).
  List<AddonModuleModel> get looseMateri {
    final Set<String> ids = chapters.map((c) => c.id).toSet();
    return modules.where((m) => !m.isChapter && !ids.contains(m.chapter)).toList();
  }

  Set<String> get moduleIds => modules.map((m) => m.id).toSet();

  String uniqueId(String base) {
    final String b = AddonModel.slugify(base).isEmpty ? 'materi' : AddonModel.slugify(base);
    final Set<String> ids = moduleIds;
    String id = b;
    int n = 2;
    while (ids.contains(id)) {
      id = '${b}_${n++}';
    }
    return id;
  }

  /// Susun ulang nomor urut seluruh materi: materi paket → (bab → materinya) …
  Future<void> _applyLayout(List<AddonModuleModel> chapterOrder, Map<String, List<AddonModuleModel>> inside, {List<AddonModuleModel>? loose}) async {
    final List<AddonModuleModel> l = <AddonModuleModel>[...(loose ?? looseMateri)];
    for (final AddonModuleModel ch in chapterOrder) {
      l
        ..add(ch)
        ..addAll(inside[ch.id] ?? materiOf(ch.id));
    }
    modules.assignAll(l); // tampil langsung
    final WriteBatch b = FirebaseFirestore.instance.batch();
    int n = 0;
    for (int i = 0; i < l.length; i++) {
      if (l[i].order != i) {
        b.update(dbRefs.addonModuleRef(addonId).doc(l[i].id), {'order': i});
        n++;
      }
    }
    if (n > 0) {
      await b.commit();
      await _markPending();
    }
  }

  Future<void> reorderChapters(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final List<AddonModuleModel> l = chapters;
    final Map<String, List<AddonModuleModel>> inside = {for (final AddonModuleModel c in l) c.id: materiOf(c.id)};
    l.insert(newIndex, l.removeAt(oldIndex));
    await _applyLayout(l, inside);
  }

  Future<void> reorderInChapter(String chapterId, int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex--;
    final List<AddonModuleModel> chs = chapters;
    final Map<String, List<AddonModuleModel>> inside = {for (final AddonModuleModel c in chs) c.id: materiOf(c.id)};
    final List<AddonModuleModel> l = inside[chapterId] ?? <AddonModuleModel>[];
    l.insert(newIndex, l.removeAt(oldIndex));
    await _applyLayout(chs, inside);
  }

  /// Tambah / ubah bab. Mengembalikan id bab.
  Future<String> saveChapter({AddonModuleModel? existing, required String title, required List<String> objectives}) async {
    final String id = existing?.id ?? uniqueId('bab_$title');
    final Map<String, dynamic> json = existing == null ? <String, dynamic>{} : await loadData(existing);
    json
      ..['type'] = 'roadmap_chapter'
      ..['id'] = id
      ..['title'] = title
      ..['objectives'] = objectives;
    await _busy('Menyimpan bab…', () async {
      await _writeModule(json, order: existing?.order ?? _nextOrder(), status: existing?.status ?? 'published');
      await _markPending();
    });
    return id;
  }

  /// Hapus bab beserta semua materinya.
  Future<void> deleteChapter(AddonModuleModel ch) async {
    await _busy('Menghapus bab…', () async {
      for (final AddonModuleModel m in [...materiOf(ch.id), ch]) {
        await dbRefs.addonModuleRef(addonId).doc(m.id).delete();
        if ((m.dataPath ?? '').isNotEmpty) {
          try {
            await _storage.ref(m.dataPath!).delete();
          } catch (_) {}
        }
      }
      await _markPending();
    });
  }

  /// Pindahkan materi ke bab lain (masuk di urutan terakhir bab tujuan).
  Future<void> moveToChapter(AddonModuleModel m, String chapterId) async {
    if (m.chapter == chapterId) return;
    await _busy('Memindahkan materi…', () async {
      final Map<String, dynamic> json = await loadData(m);
      json['chapter'] = chapterId;
      await _writeModule(json, order: m.order, status: m.status);
    });
    final List<AddonModuleModel> chs = chapters;
    final Map<String, List<AddonModuleModel>> inside = {for (final AddonModuleModel c in chs) c.id: materiOf(c.id).where((x) => x.id != m.id).toList()};
    final AddonModuleModel moved = AddonModuleModel(id: m.id, type: m.type, title: m.title, order: m.order, status: m.status, dataJson: m.dataJson, dataPath: m.dataPath, size: m.size, summary: m.summary, chapter: chapterId);
    if (chapterId.isEmpty) {
      await _applyLayout(chs, inside, loose: [...looseMateri.where((x) => x.id != m.id), moved]);
    } else {
      (inside[chapterId] ??= <AddonModuleModel>[]).add(moved);
      await _applyLayout(chs, inside, loose: looseMateri.where((x) => x.id != m.id).toList());
    }
  }

  /// Bagian (section) materi terakhir dalam bab — materi baru ikut bagian yang sama.
  Future<String> lastSection(String chapterId) async {
    for (final AddonModuleModel m in materiOf(chapterId).reversed) {
      try {
        final Map<String, dynamic> d = await loadData(m);
        final String s = '${d['section'] ?? ''}'.trim();
        if (s.isNotEmpty) return s;
      } catch (_) {}
    }
    return '';
  }

  // --------------------------------------------------------------- import banyak
  Future<({String name, Uint8List bytes})?> pickImportFile() async {
    final PlatformFile? file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['json', 'zip']);
    if (file == null) return null;
    final Uint8List? bytes = await file.readAsBytes();
    if (bytes == null) return null;
    return (name: file.name, bytes: bytes);
  }

  /// Simpan hasil import (materi + aset). Materi dengan id sama akan ditimpa.
  Future<int> confirmImport(AddonImportResult r) async {
    return _busy('Mengimpor ${r.modules.length} materi…', () async {
      for (final MapEntry<String, Uint8List> e in r.assets.entries) {
        busyText.value = 'Mengunggah aset ${e.key}…';
        await _uploadAsset(e.key, e.value);
      }
      int order = _nextOrder();
      WriteBatch b = FirebaseFirestore.instance.batch();
      int n = 0;
      for (final Map<String, dynamic> m in r.modules) {
        final String id = '${m['id']}';
        final AddonModuleModel? old = modules.firstWhereOrNull((x) => x.id == id);
        busyText.value = 'Menyimpan materi $id…';
        await _writeModule(m, order: old?.order ?? order++, status: old?.status ?? 'published', batch: b);
        if (++n % 300 == 0) {
          await b.commit();
          b = FirebaseFirestore.instance.batch();
        }
      }
      await b.commit();
      await _markPending();
      return r.modules.length;
    });
  }

  // --------------------------------------------------------------- aset
  Future<String?> pickAndUploadAsset() async {
    final PlatformFile? file = await FilePicker.pickFile(type: FileType.any);
    if (file == null) return null;
    if ((file.lengthSync() ?? 0) > 50 * 1024 * 1024) throw Exception('Ukuran file melebihi 50 MB');
    final Uint8List? bytes = await file.readAsBytes();
    if (bytes == null) throw Exception('Gagal membaca file');
    final String path = 'assets/${file.name.replaceAll(RegExp(r'[^A-Za-z0-9._\-]'), '_')}';
    await _busy('Mengunggah ${file.name}…', () => _uploadAsset(path, bytes));
    return path;
  }

  Future<void> _uploadAsset(String path, Uint8List bytes) async {
    final String storagePath = 'addons/$addonId/$path';
    final Reference ref = _storage.ref(storagePath);
    await ref.putData(bytes, SettableMetadata(contentType: AddonBundle.contentTypeFor(path)));
    final String url = await ref.getDownloadURL();
    final String docId = path.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');
    await dbRefs.addonAssetRef(addonId).doc(docId).set({
      'path': path,
      'storage_path': storagePath,
      'url': url,
      'size': bytes.length,
      'content_type': AddonBundle.contentTypeFor(path),
      'created_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _markPending();
  }

  Future<void> deleteAsset(AddonAssetModel a) async {
    try {
      await _storage.ref(a.storagePath).delete();
    } catch (_) {}
    await dbRefs.addonAssetRef(addonId).doc(a.id).delete();
    await _markPending();
  }

  // --------------------------------------------------------------- terbitkan
  /// Periksa semua materi aktif sebelum terbit.
  Future<({List<Map<String, dynamic>> modules, List<AddonIssue> issues})> collectForPublish() async {
    final List<Map<String, dynamic>> list = <Map<String, dynamic>>[];
    // paket: materi paket → bab 1 → materinya → bab 2 → …
    final List<AddonModuleModel> ordered = isPackage ? [...looseMateri, for (final AddonModuleModel ch in chapters) ...[ch, ...materiOf(ch.id)]] : modules.toList();
    for (final AddonModuleModel m in ordered.where((m) => m.isActive)) {
      list.add(await loadData(m));
    }
    final List<AddonIssue> issues = AddonValidator.validateAll(addon.value.engine, list, knownAssets: assetPaths);
    if (!addon.value.isBuiltin && list.isEmpty) issues.add(const AddonIssue('materi', 'belum ada materi aktif untuk diterbitkan'));
    return (modules: list, issues: issues);
  }

  /// Buat paket dari materi aktif → Storage → perbarui dokumen addon + riwayat rilis.
  /// [kind]: 'major' | 'minor' | 'patch'. Mengembalikan pesan error, atau null bila sukses.
  Future<String?> publish({required String kind, required String changelog, bool alsoPublishAddon = true}) async {
    try {
      return await _busy('Menyiapkan paket…', () async {
        final c = await collectForPublish();
        if (AddonValidator.hasErrors(c.issues)) return 'Masih ada ${c.issues.where((e) => e.error).length} kesalahan pada materi.';
        final AddonModel a = addon.value;
        final String version = AddonModel.nextVersion(a.packagePath == null && a.isBuiltin ? null : a.version, kind);
        final Map<String, Map<String, dynamic>> assetMap = {
          for (final AddonAssetModel x in assets) x.path: {'url': x.url, 'size': x.size, 'content_type': x.contentType},
        };
        final AddonBundle bundle = AddonBundle.build(addon: a, version: version, modules: c.modules, assets: assetMap);
        final String path = 'addons/$addonId/$version/package.json';
        busyText.value = 'Mengunggah paket v$version (${AddonModel.formatSize(bundle.bytes.length)})…';
        await _storage.ref(path).putData(bundle.bytes, SettableMetadata(contentType: 'application/json', customMetadata: {'addon_id': addonId, 'version': version}));
        busyText.value = 'Menyimpan data rilis…';
        final String? who = FirebaseAuth.instance.currentUser?.email;
        List<String> titles = c.modules.map((m) => '${m['title'] ?? m['id']}').toList();
        List<String> ids = c.modules.map((m) => '${m['id']}').toList();
        List<String>? cats;
        if (a.engine == 'roadmap') {
          // Isi Materi di Skulhub: hanya materi langkah, dikelompokkan "Bab N · judul"
          final Map<String, String> chLabel = {};
          int n = 0;
          for (final Map<String, dynamic> m in c.modules) {
            if (m['type'] == 'roadmap_chapter') chLabel['${m['id']}'] = 'Bab ${++n} · ${m['title'] ?? m['id']}';
          }
          final List<Map<String, dynamic>> steps = c.modules.where(AddonRoadmap.isStep).toList();
          titles = [for (final Map<String, dynamic> m in steps) '${m['title'] ?? m['id']}'];
          ids = [for (final Map<String, dynamic> m in steps) '${m['id']}'];
          cats = [for (final Map<String, dynamic> m in steps) chLabel['${m['chapter'] ?? ''}'] ?? 'Materi'];
        }
        if (a.engine != 'roadmap' && a.engine != 'arena') {
          // lab: percobaan dari resep dikelompokkan per "category"
          final String other = AddonEngines.isRecipeLab(a.engine) ? 'Percobaan' : 'Materi Tambahan';
          cats = [
            for (final Map<String, dynamic> m in c.modules) m['type'] == 'lab_scene' && '${m['category'] ?? ''}'.trim().isNotEmpty ? '${m['category']}'.trim() : other,
          ];
        }
        if (a.engine == 'arena') {
          // Isi Materi di Skulhub: daftar set soal (pengaturan tidak ditampilkan)
          final List<Map<String, dynamic>> sets = c.modules.where((m) => m['type'] == 'arena_set').toList();
          titles = [for (final Map<String, dynamic> m in sets) '${m['title'] ?? m['id']} · ${(m['questions'] is List) ? (m['questions'] as List).length : 0} soal'];
          ids = [for (final Map<String, dynamic> m in sets) '${m['id']}'];
          cats = [for (final Map<String, dynamic> _ in sets) 'Set Soal'];
        }
        await dbRefs.addonRef.doc(addonId).update({
          'version': version,
          'package_path': path,
          'package_size': bundle.bytes.length,
          'checksum_sha256': bundle.checksum,
          // lab bawaan: Isi Materi = materi bawaan aktif + materi tambahan; paket: hanya materi
          ...AddonEngines.contentFields(engine: a.isBuiltin ? engine : null, disabled: a.disabledBuiltin, packageTitles: titles, packageIds: ids, packageCategories: cats),
          'engine_min_version': engine?.version ?? a.engineMinVersion,
          if (a.engine == 'roadmap') 'chapter_count': c.modules.where((m) => m['type'] == 'roadmap_chapter').length,
          // daftar bab untuk halaman detail Skulhub (sebelum dipasang)
          if (a.engine == 'roadmap') 'chapter_titles': [for (final Map<String, dynamic> m in c.modules) if (m['type'] == 'roadmap_chapter') '${m['title'] ?? m['id']}'],
          'changelog': changelog,
          'pending_changes': false,
          'published_at': FieldValue.serverTimestamp(),
          'updated_at': FieldValue.serverTimestamp(),
          if (alsoPublishAddon) 'status': 'published',
        });
        await dbRefs.addonReleaseRef(addonId).doc(version).set({
          'version': version,
          'changelog': changelog,
          'package_path': path,
          'package_size': bundle.bytes.length,
          'checksum_sha256': bundle.checksum,
          'module_count': c.modules.length,
          'created_by': who,
          'created_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return null;
      });
    } catch (e) {
      debugPrint('publish addon: $e');
      return 'Gagal menerbitkan: $e';
    }
  }

  /// Unduh JSON paket rilis lama (mis. untuk cadangan).
  Future<String?> releaseUrl(AddonReleaseModel r) async {
    if ((r.packagePath ?? '').isEmpty) return null;
    return _storage.ref(r.packagePath!).getDownloadURL();
  }
}
