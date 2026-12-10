import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';

/// Nilai urut dari dokumen (Timestamp/angka) — query tanpa orderBy, diurutkan di aplikasi.
int _sortValue(DocumentSnapshot d, String field) {
  final dynamic v = (d.data() as Map<String, dynamic>?)?[field];
  if (v is Timestamp) return v.millisecondsSinceEpoch;
  if (v is num) return v.toInt();
  return 0;
}


class AddonListController extends GetxController {
  final BuildContext context;
  AddonListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final _allItems = RxList<AddonModel>([]);
  final filteredItems = RxList<AddonModel>([]);
  final searchQuery = RxString('');
  final subjectFilter = RxString('all');
  final firstLoading = RxBool(true);
  final forceFreeAll = RxBool(false);

  StreamSubscription? _settingSub;

  @override
  void onInit() {
    super.onInit();
    getAllData();
    _settingSub = dbRefs.addonSettingRef.snapshots().listen((d) => forceFreeAll.value = AddonSettingsModel.fromFirestore(d).forceFreeAll, onError: (e) => debugPrint('addon settings: $e'));
    everAll([searchQuery, subjectFilter], (_) => _applyFilter());
  }

  @override
  void onClose() {
    _settingSub?.cancel();
    super.onClose();
  }

  Future<void> getAllData() async {
    firstLoading.value = true;
    try {
      // tanpa orderBy: urutkan terbaru di aplikasi
      final snap = await dbRefs.addonRef.get();
      final List<DocumentSnapshot> docs = List<DocumentSnapshot>.from(snap.docs)..sort((a, b) => _sortValue(b, 'created_at').compareTo(_sortValue(a, 'created_at')));
      _allItems.assignAll(docs.map((d) => AddonModel.fromFirestore(d)));
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading addons: $e');
    } finally {
      firstLoading.value = false;
    }
  }

  Future<void> refreshData() => getAllData();

  void search(String q) {
    final String t = q.trim();
    if (searchQuery.value != t) searchQuery.value = t;
  }

  /// Mapel untuk filter: mapel baku + mapel bebas yang dipakai paket.
  List<String> get subjects => <String>{...AddonSubject.all, for (final AddonModel a in _allItems) if ((a.subject ?? '').isNotEmpty) a.subject!}.toList();

  void _applyFilter() {
    final String q = searchQuery.value.toLowerCase();
    filteredItems.assignAll(_allItems.where((a) {
      final String f = subjectFilter.value;
      if (f == 'legacy' && !a.isLegacy) return false;
      if (f.startsWith('type:') && a.type != f.substring(5)) return false;
      if (f != 'all' && f != 'legacy' && !f.startsWith('type:') && a.subject != f) return false;
      if (q.isEmpty) return true;
      return '${a.title} ${a.id} ${a.engine} ${a.subjectLabel} ${a.tags.join(' ')}'.toLowerCase().contains(q);
    }));
  }

  void _replace(AddonModel updated) {
    final int i = _allItems.indexWhere((e) => e.id == updated.id);
    if (i != -1) _allItems[i] = updated;
    final int j = filteredItems.indexWhere((e) => e.id == updated.id);
    if (j != -1) filteredItems[j] = updated;
  }

  // --------------------------------------------------------------- lab bawaan
  /// Lab bawaan yang belum ditambahkan (ditampilkan sebagai kartu "Aktifkan").
  List<AddonEngineSpec> get pendingBuiltins => AddonEngines.builtins.where((e) => !_allItems.any((a) => a.engine == e.id)).toList();

  /// Aktifkan lab bawaan: buat dokumen addon siap pakai (tanpa materi).
  Future<bool> activateBuiltin(AddonEngineSpec e, {required String access, Timestamp? freeUntil, required bool publish}) async {
    final String id = e.defaultAddonId ?? AddonModel.slugify(e.name);
    try {
      final DocumentSnapshot exist = await dbRefs.addonRef.doc(id).get();
      if (exist.exists) {
        if (context.mounted) NotificationWidget(title: 'Sudah ada', description: 'Addon dengan ID "$id" sudah ada di daftar.').error(context);
        await getAllData();
        return false;
      }
      await dbRefs.addonRef.doc(id).set({
        'id': id,
        'title': e.defaultTitle ?? e.name,
        'subtitle': e.defaultSubtitle ?? '',
        'description': e.description,
        'type': e.defaultType,
        'subject': e.subject,
        'engine': e.id,
        'content_source': AddonContentSource.builtin,
        'engine_min_version': e.version,
        'version': '1.0.0',
        ...AddonModel.accessFields(access, freeUntil),
        'grade_levels': <String>[],
        'tags': <String>[],
        'status': publish ? 'published' : 'draft',
        'total_installs': 0,
        ...AddonEngines.contentFields(engine: e),
        'pending_changes': false,
        'enabled_schools': <String>[],
        'search_index': '${e.defaultTitle ?? e.name} ${AddonSubject.label(e.subject)}'.toLowerCase().split(RegExp(r'\s+')),
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await getAllData();
      if (context.mounted) {
        NotificationWidget(title: 'Lab diaktifkan', description: '${e.defaultTitle ?? e.name} ${publish ? 'sudah tampil di Skulhub' : 'tersimpan sebagai draft'} (${AddonAccess.label(access)}).').success(context);
      }
      return true;
    } catch (err) {
      debugPrint('activate builtin: $err');
      if (context.mounted) NotificationWidget(title: 'Error', description: 'Gagal mengaktifkan lab.').error(context);
      return false;
    }
  }

  // --------------------------------------------------------------- aksi
  Future<void> togglePublishStatus(AddonModel data, bool isPublished) async {
    if (isPublished && !data.isBuiltin && (data.packagePath ?? '').isEmpty) {
      NotificationWidget(title: 'Belum ada materi terbit', description: 'Addon "${data.title}" belum punya paket. Buka menu Materi lalu tekan Terbitkan versi terlebih dahulu.').error(context);
      return;
    }
    final String status = isPublished ? 'published' : 'draft';
    try {
      await dbRefs.addonRef.doc(data.id).update({'status': status, 'updated_at': FieldValue.serverTimestamp()});
      _replace(data.copyWith(status: status));
    } catch (e) {
      debugPrint('toggle addon: $e');
      if (context.mounted) NotificationWidget(title: 'Error', description: 'Gagal mengubah status addon.').error(context);
    }
  }

  Future<void> setAccess(AddonModel data, String access, Timestamp? freeUntil) async {
    try {
      await dbRefs.addonRef.doc(data.id).update({...AddonModel.accessFields(access, freeUntil), 'updated_at': FieldValue.serverTimestamp()});
      _replace(data.copyWith(access: access, freeUntil: freeUntil, clearFreeUntil: access != AddonAccess.freeUntil));
      if (context.mounted) NotificationWidget(title: 'Akses diperbarui', description: '${data.title}: ${AddonAccess.label(access)}${access == AddonAccess.freeUntil && freeUntil != null ? ' (${freeUntil.toDate().day}/${freeUntil.toDate().month}/${freeUntil.toDate().year})' : ''}').success(context);
    } catch (e) {
      debugPrint('set access: $e');
      if (context.mounted) NotificationWidget(title: 'Error', description: 'Gagal mengubah akses.').error(context);
    }
  }

  Future<void> setForceFreeAll(bool v) async {
    final bool old = forceFreeAll.value;
    forceFreeAll.value = v;
    try {
      await dbRefs.addonSettingRef.set({'force_free_all': v, 'updated_at': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    } catch (e) {
      forceFreeAll.value = old;
      if (context.mounted) NotificationWidget(title: 'Error', description: 'Gagal menyimpan pengaturan.').error(context);
    }
  }

  /// Hapus addon beserta materi, aset (data), dan riwayat rilis.
  /// File di Storage tidak dihapus otomatis (aman bila user masih memakai versi lama).
  Future<void> _deleteStorageFolder(Reference dir) async {
    try {
      final ListResult r = await dir.listAll();
      await Future.wait(r.items.map((f) => f.delete().catchError((_) {})));
      for (final Reference p in r.prefixes) {
        await _deleteStorageFolder(p);
      }
    } catch (e) {
      debugPrint('hapus storage ${dir.fullPath}: $e');
    }
  }

  Future<bool> deleteData({required AddonModel data}) async {
    try {
      for (final CollectionReference ref in [dbRefs.addonModuleRef(data.id!), dbRefs.addonAssetRef(data.id!), dbRefs.addonReleaseRef(data.id!)]) {
        final snap = await ref.get();
        WriteBatch b = FirebaseFirestore.instance.batch();
        int n = 0;
        for (final d in snap.docs) {
          b.delete(d.reference);
          if (++n % 400 == 0) {
            await b.commit();
            b = FirebaseFirestore.instance.batch();
          }
        }
        await b.commit();
      }
      await dbRefs.addonRef.doc(data.id).delete();
      // file di Storage (paket, aset, JSON besar, sampul) — dibersihkan sebisanya
      await _deleteStorageFolder(FirebaseStorage.instance.ref('addons/${data.id}'));
      if ((data.coverImage ?? '').contains('addon_covers')) {
        try {
          await FirebaseStorage.instance.refFromURL(data.coverImage!).delete();
        } catch (_) {}
      }
      _allItems.removeWhere((e) => e.id == data.id);
      _applyFilter();
      return true;
    } catch (e) {
      debugPrint('delete addon: $e');
      return false;
    }
  }
}
