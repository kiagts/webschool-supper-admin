// ============================================================================
// PUSTAKA 3D (server) — dua pustaka dengan tampilan & alur yang sama:
//
// • PUSTAKA DUNIA 3D   (AddonWorldLibraryDialog)
//   Firestore addon_worlds/{id}      { title, version, path, size, base, active, props, updated_at }
//   Storage   addon_worlds/{id}/v{version}.zip   (world.json + kit.glb + tekstur)
//   Paket: "kit": "<id>" (atau "world": "<id>") — Jelajah 3D & Lari 3D.
//
// • PUSTAKA KARAKTER 3D (AddonCharacterLibraryDialog)
//   Firestore addon_characters/{id}  { title, version, path, size, role, active, thumb, updated_at }
//   Storage   addon_characters/{id}/v{version}.zip (character.json + model.glb + preview.png)
//   Paket: "character": "<id>" (pemain), rooms[].enemy: "<id>" (penjaga), "pets": ["<id>"].
//
// Satu zip boleh berisi BANYAK zip (paket kumpulan) → semua diperiksa & diunggah
// sekaligus. Global (tidak terikat paket): dibuka dari halaman daftar Addon lewat
// tombol "Pustaka 3D" (AddonLibrary3DDialog, tab Dunia | Karakter).
// Tanpa setState: ValueNotifier.
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../model/marketplace/addon/addon_pack.dart';

const Color _ink = Color(0xFF2B3150);
const Color _sub = Color(0xFF6B7290);
const Color _soft = Color(0xFFF4F5FB);
const Color _peri = Color(0xFF5B6BD6);
const Color _red = Color(0xFFC2455E);

TextStyle _t(double s, {Color c = _ink, FontWeight w = FontWeight.w400, double? h}) => TextStyle(fontSize: s, color: c, fontWeight: w, height: h);

final RegExp _idRe = RegExp(r'^[a-z0-9_]{3,40}$');

/// Hasil pemeriksaan satu zip sebelum diunggah.
class _Check {
  _Check(this.name, this.bytes, this.json, this.errors, this.notes, {this.extra = const {}, this.thumb});
  final String name;
  final Uint8List bytes;
  final Map<String, dynamic> json;
  final List<String> errors, notes;

  /// Kolom tambahan dokumen Firestore.
  final Map<String, dynamic> extra;

  /// Gambar kecil (karakter) diunggah terpisah agar daftar bisa menampilkannya.
  final Uint8List? thumb;
  bool get ok => errors.isEmpty;
  String get id => '${json['id'] ?? ''}';
}

/// Pengaturan satu jenis pustaka.
class _LibKind {
  const _LibKind({
    required this.collection,
    required this.manifest,
    required this.title,
    required this.subtitle,
    required this.noun,
    required this.icon,
    required this.tint,
    required this.gradient,
    required this.empty,
    required this.usage,
    required this.line,
    required this.check,
    required this.deleteNote,
  });
  final String collection, manifest, title, subtitle, noun, empty, deleteNote;
  final IconData icon;
  final Color tint;
  final List<Color> gradient;
  final String Function(String id) usage;
  final String Function(String id, Map<String, dynamic> d) line;
  final _Check Function(String name, Uint8List zip, Map<String, Uint8List> files, String prefix, Map<String, dynamic> j) check;
}

// ---------------------------------------------------------------------------- DUNIA
const Set<String> _worldRoles = {'edge', 'tall', 'far', 'interior', 'landmark', 'scatter', 'detail', 'shore', 'float'};
const Set<String> _worldBases = {'hutan', 'senja', 'salju', 'museum', 'kota', 'pantai', 'taman', 'sekolah'};

_Check _checkWorld(String name, Uint8List zip, Map<String, Uint8List> files, String prefix, Map<String, dynamic> j) {
  final List<String> errors = <String>[], notes = <String>[];
  bool has(dynamic n) => n is String && n.isNotEmpty && files.containsKey('$prefix$n');
  final String id = '${j['id'] ?? ''}'.trim();
  if (!_idRe.hasMatch(id)) errors.add('"id" wajib: huruf kecil/angka/garis bawah, 3–40 karakter (mis. "hutan_tropis")');
  if ('${j['title'] ?? ''}'.trim().isEmpty) errors.add('"title" wajib diisi');
  if (j['version'] is! num) errors.add('"version" wajib angka (naikkan setiap kali kit diperbarui)');
  final String base = '${j['base'] ?? 'hutan'}';
  if (!_worldBases.contains(base)) notes.add('"base" sebaiknya salah satu: ${_worldBases.join(', ')} (dipakai untuk musuh, partikel, air)');
  final String model = '${j['model'] ?? 'kit.glb'}';
  if (!has(model)) errors.add('model "$model" tidak ada di zip');
  final Map sky = j['sky'] is Map ? j['sky'] as Map : const {};
  if (sky['hdri'] != null && !has(sky['hdri'])) errors.add('foto langit "${sky['hdri']}" tidak ada di zip');
  if (sky['hdri'] == null) notes.add('tanpa foto langit (HDRI) — langit memakai warna tema dasar');
  final Map ground = j['ground'] is Map ? j['ground'] as Map : const {};
  if (ground['texture'] != null && !has(ground['texture'])) errors.add('tekstur tanah "${ground['texture']}" tidak ada di zip');
  final Map path = j['path'] is Map ? j['path'] as Map : const {};
  if (path['texture'] != null && !has(path['texture'])) errors.add('tekstur jalan "${path['texture']}" tidak ada di zip');
  final List props = j['props'] is List ? j['props'] as List : const [];
  if (props.isEmpty) errors.add('"props" kosong — isi daftar benda dari kit.glb');
  final Set<String> roles = <String>{};
  for (int i = 0; i < props.length; i++) {
    final dynamic p = props[i];
    if (p is! Map || '${p['node'] ?? ''}'.isEmpty) {
      errors.add('props[$i]: isi "node" (nama benda di kit.glb)');
      continue;
    }
    final String r = '${p['role'] ?? 'scatter'}';
    if (!_worldRoles.contains(r)) errors.add('props[$i].role "$r" tidak dikenal (${_worldRoles.join(', ')})');
    roles.add(r);
  }
  for (final String need in const ['edge', 'tall']) {
    if (!roles.contains(need)) notes.add('belum ada benda peran "$need" — tepi area memakai bentuk bawaan');
  }
  final num ponds = j['ponds'] is num ? j['ponds'] as num : 0;
  if (ponds > 0 && !roles.contains('shore')) notes.add('ada kolam tetapi tanpa benda peran "shore" — tepi kolam polos');
  final String enemy = '${j['enemy'] ?? ''}';
  if (enemy.isNotEmpty && !_idRe.hasMatch(enemy)) notes.add('"enemy": isi jamur/kumbang/bola/robot/kepiting atau id dari Pustaka Karakter 3D');
  final double mb = zip.length / 1e6;
  if (mb > 12) notes.add('ukuran ${mb.toStringAsFixed(1)} MB — usahakan ≤ 8 MB agar cepat diunduh di HP');
  return _Check(name, zip, j, errors, notes, extra: {'base': base, 'props': props.length, if (enemy.isNotEmpty) 'enemy': enemy});
}

// ---------------------------------------------------------------------------- KARAKTER
const Set<String> _charRoles = {'player', 'enemy', 'flyer', 'pet'};

_Check _checkCharacter(String name, Uint8List zip, Map<String, Uint8List> files, String prefix, Map<String, dynamic> j) {
  final List<String> errors = <String>[], notes = <String>[];
  bool has(dynamic n) => n is String && n.isNotEmpty && files.containsKey('$prefix$n');
  final String id = '${j['id'] ?? ''}'.trim();
  if (!_idRe.hasMatch(id)) errors.add('"id" wajib: huruf kecil/angka/garis bawah, 3–40 karakter (mis. "bunny")');
  if ('${j['title'] ?? ''}'.trim().isEmpty) errors.add('"title" wajib diisi');
  if (j['version'] is! num) errors.add('"version" wajib angka (naikkan setiap kali karakter diperbarui)');
  final String role = '${j['role'] ?? 'player'}';
  if (!_charRoles.contains(role)) errors.add('"role" pilih: ${_charRoles.join(', ')}');
  final String model = '${j['model'] ?? 'model.glb'}';
  if (!has(model)) errors.add('model "$model" tidak ada di zip');
  if (j['scale'] is! num || (j['scale'] as num) <= 0) errors.add('"scale" wajib angka > 0 (satuan model → meter)');
  final Map anim = j['anim'] is Map ? j['anim'] as Map : const {};
  if (anim.isEmpty) notes.add('tanpa "anim" — game mencoba nama klip umum (Idle, Run, Walk, Jump)');
  if (role == 'player' && anim['run'] == null) notes.add('karakter pemain sebaiknya punya klip "run"');
  if ((role == 'enemy' || role == 'pet') && anim['walk'] == null) notes.add('musuh/hewan sebaiknya punya klip "walk"');
  final Uint8List? thumb = files['${prefix}preview.png'];
  if (thumb == null) notes.add('tanpa preview.png — daftar menampilkan ikon');
  final double mb = zip.length / 1e6;
  if (mb > 4) notes.add('ukuran ${mb.toStringAsFixed(1)} MB — karakter sebaiknya ≤ 2 MB');
  return _Check(name, zip, j, errors, notes, extra: {'role': role, 'anims': anim.length}, thumb: thumb);
}

String _roleLabel(String r) => switch (r) {
      'player' => 'pemain',
      'enemy' => 'musuh',
      'flyer' => 'musuh terbang',
      'pet' => 'hewan',
      _ => r,
    };

final _LibKind _worldKind = _LibKind(
  collection: 'addon_worlds',
  manifest: 'world.json',
  title: 'Pustaka Dunia 3D',
  subtitle: 'Model & tekstur dunia dipakai bersama semua paket',
  noun: 'kit',
  icon: Icons.public_rounded,
  tint: const Color(0xFF1F9D6B),
  gradient: const [Color(0xFFEAF8F1), Color(0xFFCDEEDD)],
  empty: 'Belum ada kit dunia. Unggah zip kit (world.json + kit.glb + tekstur), atau satu zip berisi banyak kit. Tanpa kit, Jelajah 3D & Lari 3D memakai tema bawaan.',
  usage: (id) => '"kit": "$id"',
  line: (id, d) => '"kit": "$id" · v${d['version'] ?? 1} · dasar ${d['base'] ?? 'hutan'} · ${d['props'] ?? 0} benda · ${(((d['size'] as num?) ?? 0) / 1e6).toStringAsFixed(1)} MB',
  check: _checkWorld,
  deleteNote: 'Paket yang memakai kit ini akan kembali ke tema bawaan. Perangkat yang sudah mengunduh tetap memakai salinannya.',
);

final _LibKind _charKind = _LibKind(
  collection: 'addon_characters',
  manifest: 'character.json',
  title: 'Pustaka Karakter 3D',
  subtitle: 'Karakter & monster beranimasi untuk semua paket',
  noun: 'karakter',
  icon: Icons.pets_rounded,
  tint: const Color(0xFF7A5BD6),
  gradient: const [Color(0xFFF1ECFD), Color(0xFFDCD2FA)],
  empty: 'Belum ada karakter. Unggah zip karakter (character.json + model.glb + preview.png), atau satu zip berisi banyak karakter. Tanpa karakter, game memakai karakter bawaan.',
  usage: (id) => '"character": "$id"',
  line: (id, d) => '"$id" · ${_roleLabel('${d['role'] ?? 'player'}')} · v${d['version'] ?? 1} · ${d['anims'] ?? 0} animasi · ${(((d['size'] as num?) ?? 0) / 1e6).toStringAsFixed(2)} MB',
  check: _checkCharacter,
  deleteNote: 'Paket yang memakai karakter ini akan kembali ke karakter bawaan. Perangkat yang sudah mengunduh tetap memakai salinannya.',
);

// ---------------------------------------------------------------------------- dialog
/// Pustaka 3D global (tidak terikat paket): tab Dunia & Karakter.
/// Dibuka dari halaman daftar Addon (tombol "Pustaka 3D").
class AddonLibrary3DDialog extends StatefulWidget {
  const AddonLibrary3DDialog({super.key, this.characters = false});

  /// Tab awal: true = Karakter.
  final bool characters;

  static Future<void> show(BuildContext context, {bool characters = false}) =>
      showDialog<void>(context: context, builder: (_) => AddonLibrary3DDialog(characters: characters));

  @override
  State<AddonLibrary3DDialog> createState() => _AddonLibraryDialogState();
}

/// Nama lama (tetap ada agar pemanggil lama tidak rusak).
class AddonWorldLibraryDialog {
  static Future<void> show(BuildContext context) => AddonLibrary3DDialog.show(context);
}

class AddonCharacterLibraryDialog {
  static Future<void> show(BuildContext context) => AddonLibrary3DDialog.show(context, characters: true);
}

class _AddonLibraryDialogState extends State<AddonLibrary3DDialog> {
  late final ValueNotifier<bool> _tab = ValueNotifier<bool>(widget.characters);
  final ValueNotifier<String?> _busy = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _msg = ValueNotifier<String?>(null);

  _LibKind get k => _tab.value ? _charKind : _worldKind;
  CollectionReference<Map<String, dynamic>> _colOf(_LibKind kind) => FirebaseFirestore.instance.collection(kind.collection);

  @override
  void dispose() {
    _tab.dispose();
    _busy.dispose();
    _msg.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ periksa zip (tunggal / kumpulan)
  List<_Check> _checkAll(_LibKind kind, String name, Uint8List zip) {
    Map<String, Uint8List> files;
    try {
      files = AddonZipReader.read(zip);
    } catch (e) {
      return [_Check(name, zip, const {}, ['zip tidak bisa dibaca: $e'], const [])];
    }
    final String? jk = files.keys.where((f) => f.endsWith(kind.manifest) && !f.contains('__MACOSX')).firstOrNull;
    if (jk != null) return [_one(kind, name, zip, files, jk)];
    // zip kumpulan: berisi zip-zip lain
    final List<_Check> out = <_Check>[];
    final List<String> inner = files.keys.where((f) => f.toLowerCase().endsWith('.zip') && !f.contains('__MACOSX')).toList()..sort();
    for (final String f in inner) {
      final Uint8List b = files[f]!;
      final String n = f.split('/').last;
      try {
        final Map<String, Uint8List> fs = AddonZipReader.read(b);
        final String? m = fs.keys.where((x) => x.endsWith(kind.manifest) && !x.contains('__MACOSX')).firstOrNull;
        out.add(m == null ? _Check(n, b, const {}, ['${kind.manifest} tidak ada di zip'], const []) : _one(kind, n, b, fs, m));
      } catch (e) {
        out.add(_Check(n, b, const {}, ['zip tidak bisa dibaca: $e'], const []));
      }
    }
    if (out.isEmpty) {
      final _LibKind other = identical(kind, _worldKind) ? _charKind : _worldKind;
      final bool wrongTab = files.keys.any((f) => f.endsWith(other.manifest));
      return [
        _Check(name, zip, const {}, [
          wrongTab ? 'zip ini berisi ${other.noun} — buka tab ${identical(other, _worldKind) ? 'Dunia' : 'Karakter'} untuk mengunggahnya' : '${kind.manifest} tidak ada di zip (dan tidak berisi zip ${kind.noun} lain)',
        ], const [])
      ];
    }
    return out;
  }

  _Check _one(_LibKind kind, String name, Uint8List zip, Map<String, Uint8List> files, String manifestKey) {
    final String prefix = manifestKey.substring(0, manifestKey.length - kind.manifest.length);
    try {
      final Map<String, dynamic> j = (jsonDecode(utf8.decode(files[manifestKey]!)) as Map).cast<String, dynamic>();
      return kind.check(name, zip, files, prefix, j);
    } catch (e) {
      return _Check(name, zip, const {}, ['${kind.manifest} bukan JSON yang benar: $e'], const []);
    }
  }

  // ------------------------------------------------------------------ unggah
  Future<void> _upload() async {
    final _LibKind kind = k;
    final PlatformFile? f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['zip']);
    if (f == null) return;
    final Uint8List? bytes = await f.readAsBytes();
    if (bytes == null) return;
    final List<_Check> all = _checkAll(kind, f.name, bytes);
    if (!mounted) return;
    final bool? go = await showDialog<bool>(context: context, builder: (ctx) => _CheckDialog(kind: kind, file: f.name, checks: all));
    if (go != true) return;
    final List<_Check> ready = all.where((c) => c.ok).toList();
    final List<String> done = <String>[], failed = <String>[];
    for (int i = 0; i < ready.length; i++) {
      final _Check c = ready[i];
      final int ver = (c.json['version'] as num).toInt();
      _busy.value = 'Mengunggah ${c.id} (${i + 1}/${ready.length})…';
      try {
        final String path = '${kind.collection}/${c.id}/v$ver.zip';
        await FirebaseStorage.instance.ref(path).putData(c.bytes, SettableMetadata(contentType: 'application/zip', customMetadata: {'id': c.id, 'version': '$ver'}));
        String? thumb;
        final Uint8List? tb = c.thumb;
        if (tb != null) {
          try {
            final Reference tr = FirebaseStorage.instance.ref('${kind.collection}/${c.id}/preview.png');
            await tr.putData(tb, SettableMetadata(contentType: 'image/png'));
            thumb = await tr.getDownloadURL();
          } catch (_) {}
        }
        await _colOf(kind).doc(c.id).set({
          'title': '${c.json['title']}',
          'version': ver,
          'path': path,
          'size': c.bytes.length,
          'active': true,
          ...c.extra,
          if (thumb != null) 'thumb': thumb,
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        done.add(c.id);
      } catch (e) {
        failed.add('${c.id}: $e');
      }
    }
    _busy.value = null;
    _msg.value = [
      if (done.length == 1) '${kind.noun[0].toUpperCase()}${kind.noun.substring(1)} "${done.first}" tersimpan. Paket memakainya dengan ${kind.usage(done.first)}.',
      if (done.length > 1) '${done.length} ${kind.noun} tersimpan: ${done.join(', ')}.',
      if (failed.isNotEmpty) 'Gagal: ${failed.join(' · ')}',
    ].join(' ');
  }

  Future<void> _toggle(_LibKind kind, String id, bool active) => _colOf(kind).doc(id).update({'active': active});

  Future<void> _delete(_LibKind kind, String id, String path) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Hapus ${kind.noun} "$id"?', style: _t(15, w: FontWeight.w600)),
        content: Text(kind.deleteNote, style: _t(13, c: _sub, h: 1.4)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), style: FilledButton.styleFrom(backgroundColor: _red), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    _busy.value = 'Menghapus…';
    try {
      for (final String p in [path, if (identical(kind, _charKind)) '${kind.collection}/$id/preview.png']) {
        if (p.isEmpty) continue;
        try {
          await FirebaseStorage.instance.ref(p).delete();
        } catch (_) {}
      }
      await _colOf(kind).doc(id).delete();
    } finally {
      _busy.value = null;
    }
  }

  // ------------------------------------------------------------------ tampilan
  Widget _avatar(_LibKind kind, Map<String, dynamic> d) {
    final String thumb = '${d['thumb'] ?? ''}';
    final Widget icon = Icon(kind.icon, size: 20, color: kind.tint);
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: kind.gradient)),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: thumb.isEmpty ? icon : Image.network(thumb, width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_, __, ___) => icon),
    );
  }

  /// Dua pil lembut: Dunia | Karakter.
  Widget _tabs(bool chars) {
    Widget pill(String label, IconData icon, bool on, _LibKind kind, bool value) => Expanded(
          child: GestureDetector(
            onTap: () {
              if (_busy.value != null) return;
              _tab.value = value;
              _msg.value = null;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 38,
              decoration: BoxDecoration(
                color: on ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: on ? [BoxShadow(color: kind.tint.withOpacity(0.14), blurRadius: 10, offset: const Offset(0, 3))] : null,
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: 17, color: on ? kind.tint : _sub),
                const SizedBox(width: 6),
                Text(label, style: _t(13, c: on ? _ink : _sub, w: on ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          ),
        );
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 6, 22, 6),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(15)),
      child: Row(children: [
        pill('Dunia', Icons.forest_rounded, !chars, _worldKind, false),
        const SizedBox(width: 4),
        pill('Karakter', Icons.pets_rounded, chars, _charKind, true),
      ]),
    );
  }

  Widget _list(_LibKind kind) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey<String>(kind.collection),
        stream: _colOf(kind).snapshots(),
        builder: (_, snap) {
          if (snap.hasError) return Padding(padding: const EdgeInsets.all(24), child: Text('Tidak bisa memuat daftar: ${snap.error}', style: _t(12.5, c: _red)));
          if (!snap.hasData) return const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)));
          final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs = snap.data!.docs.toList()
            ..sort((a, b) {
              final int r = '${a.data()['role'] ?? ''}'.compareTo('${b.data()['role'] ?? ''}');
              return r != 0 ? r : '${a.data()['title']}'.compareTo('${b.data()['title']}');
            });
          if (docs.isEmpty) {
            return Padding(padding: const EdgeInsets.all(28), child: Text(kind.empty, textAlign: TextAlign.center, style: _t(13, c: _sub, h: 1.45)));
          }
          return ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final Map<String, dynamic> d = docs[i].data();
              final bool active = d['active'] != false;
              return Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
                decoration: BoxDecoration(color: _soft, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    _avatar(kind, d),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${d['title'] ?? docs[i].id}', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13.5, w: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(kind.line(docs[i].id, d), maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(11.5, c: _sub)),
                        ],
                      ),
                    ),
                    Tooltip(message: active ? 'Aktif' : 'Nonaktif', child: Switch.adaptive(value: active, activeColor: kind.tint, onChanged: (v) => _toggle(kind, docs[i].id, v))),
                    IconButton(tooltip: 'Hapus', onPressed: () => _delete(kind, docs[i].id, '${d['path'] ?? ''}'), icon: const Icon(Icons.delete_outline_rounded, size: 20, color: _red)),
                  ],
                ),
              );
            },
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 680, maxHeight: screen.height * 0.88),
        child: ValueListenableBuilder<bool>(
          valueListenable: _tab,
          builder: (_, chars, __) {
            final _LibKind kind = chars ? _charKind : _worldKind;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 12, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFFEAF8F1), Color(0xFFE6DEFB)])),
                        child: const Icon(Icons.view_in_ar_rounded, size: 21, color: _peri),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pustaka 3D', style: _t(16, w: FontWeight.w600)),
                            Text('Dunia & karakter 3D, dipakai bersama semua paket', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12, c: _sub)),
                          ],
                        ),
                      ),
                      IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: _sub)),
                    ],
                  ),
                ),
                _tabs(chars),
                ValueListenableBuilder<String?>(
                  valueListenable: _msg,
                  builder: (_, m, __) => m == null
                      ? const SizedBox.shrink()
                      : Container(
                          margin: const EdgeInsets.fromLTRB(22, 4, 22, 4),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFFEEF0FC), borderRadius: BorderRadius.circular(12)),
                          child: Row(children: [
                            const Icon(Icons.info_outline_rounded, size: 16, color: _peri),
                            const SizedBox(width: 8),
                            Expanded(child: Text(m, maxLines: 6, overflow: TextOverflow.ellipsis, style: _t(12.5, h: 1.35))),
                          ]),
                        ),
                ),
                Flexible(child: _list(kind)),
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE8EAF3)))),
                  child: ValueListenableBuilder<String?>(
                    valueListenable: _busy,
                    builder: (_, b, __) => Row(
                      children: [
                        Expanded(child: Text(b ?? 'Versi baru menimpa yang lama; HP mengunduh ulang otomatis. Satu zip boleh berisi banyak ${kind.noun}.', maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(12, c: _sub))),
                        const SizedBox(width: 10),
                        FilledButton.icon(
                          onPressed: b != null ? null : _upload,
                          icon: b != null ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.upload_rounded, size: 18),
                          label: Text('Unggah ${kind.noun} (.zip)'),
                          style: FilledButton.styleFrom(backgroundColor: kind.tint, minimumSize: const Size(0, 44), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CheckDialog extends StatelessWidget {
  const _CheckDialog({required this.kind, required this.file, required this.checks});
  final _LibKind kind;
  final String file;
  final List<_Check> checks;

  @override
  Widget build(BuildContext context) {
    final int ok = checks.where((c) => c.ok).length;
    final int size = checks.fold(0, (s, c) => s + c.bytes.length);
    final bool single = checks.length == 1;
    final String title = ok == checks.length
        ? (single ? '${kind.noun[0].toUpperCase()}${kind.noun.substring(1)} siap diunggah' : '$ok ${kind.noun} siap diunggah')
        : (ok == 0 ? 'Perlu diperbaiki' : '$ok dari ${checks.length} ${kind.noun} siap');
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title, style: _t(15.5, w: FontWeight.w600)),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('$file · ${(size / 1e6).toStringAsFixed(1)} MB', maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(12.5, c: _sub)),
              for (final _Check c in checks) _card(c, single),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        FilledButton(
          onPressed: ok > 0 ? () => Navigator.pop(context, true) : null,
          style: FilledButton.styleFrom(backgroundColor: kind.tint),
          child: Text(ok > 1 ? 'Unggah $ok' : 'Unggah'),
        ),
      ],
    );
  }

  Widget _card(_Check c, bool single) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.ok ? _soft : const Color(0xFFFFF5F6), borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(c.ok ? Icons.check_circle_rounded : Icons.error_outline_rounded, size: 17, color: c.ok ? kind.tint : _red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  c.ok ? '"${c.json['title']}" · ${kind.usage(c.id)} · versi ${c.json['version']}' : c.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _t(13, w: FontWeight.w500),
                ),
              ),
              Text('${(c.bytes.length / 1e6).toStringAsFixed(1)} MB', style: _t(11.5, c: _sub)),
            ]),
            for (final String e in c.errors) _line(e, _red, const Color(0xFFFFEDEF), Icons.error_outline_rounded),
            if (single || c.notes.length <= 2)
              for (final String n in c.notes) _line(n, const Color(0xFFB45309), const Color(0xFFFFF7E8), Icons.lightbulb_outline_rounded)
            else
              _line('${c.notes.length} catatan kecil (tidak menghalangi unggah)', const Color(0xFFB45309), const Color(0xFFFFF7E8), Icons.lightbulb_outline_rounded),
          ],
        ),
      );

  Widget _line(String text, Color c, Color bg, IconData icon) => Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 15, color: c),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: _t(12, h: 1.35))),
        ]),
      );
}
