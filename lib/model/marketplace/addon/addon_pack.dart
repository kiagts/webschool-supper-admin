// ============================================================================
// ADDON — VALIDASI MATERI, IMPORT (JSON / zip), dan PEMBUAT PAKET TERBIT
// Format paket hasil "Terbitkan" sama dengan yang dibaca Skulhub:
//   { "schema_version": 1,
//     "manifest": { id, engine, engine_min_version, version, title, content_source },
//     "modules":  [ {...materi...} ],
//     "assets":   { "assets/apple.png": { "url": "...", "size": 1234 } } }
// ============================================================================

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import 'addon_arena.dart';
import 'addon_engines.dart';
import 'addon_game_types.dart';
import 'addon_model.dart';
import 'addon_play.dart';
import 'addon_roadmap.dart';

class AddonIssue {
  final String path;
  final String message;
  final bool error; // false = peringatan
  const AddonIssue(this.path, this.message, {this.error = true});
  @override
  String toString() => '${error ? '✗' : '⚠'} $path — $message';
}

// ============================================================================
// VALIDASI
// ============================================================================
class AddonValidator {
  static bool hasErrors(List<AddonIssue> l) => l.any((e) => e.error);

  /// Validasi satu materi untuk engine [engineId].
  /// [knownAssets] = path aset yang sudah diunggah (untuk cek rujukan "assets/...").
  static List<AddonIssue> validateModule(String? engineId, Map<String, dynamic> m, {String path = 'materi', Set<String>? knownAssets}) {
    final List<AddonIssue> out = <AddonIssue>[];
    final AddonEngineSpec? e = AddonEngines.of(engineId);
    final String id = '${m['id'] ?? ''}'.trim();
    if (id.isEmpty) {
      out.add(AddonIssue('$path.id', 'wajib diisi (huruf kecil, angka, garis bawah)'));
    } else if (!RegExp(r'^[a-z0-9_\-]+$').hasMatch(id)) {
      out.add(AddonIssue('$path.id', 'hanya boleh huruf kecil, angka, "_" atau "-"'));
    }
    if ('${m['title'] ?? ''}'.trim().isEmpty) out.add(AddonIssue('$path.title', 'wajib diisi'));
    final String type = '${m['type'] ?? ''}';
    if (e == null) {
      out.add(AddonIssue(path, 'engine addon belum dipilih / tidak dikenal'));
      return out;
    }
    // roadmap: setiap langkah diperiksa menurut engine langkahnya sendiri
    if (e.id == 'roadmap') {
      AddonRoadmap.checkModule(m, path, out);
      if (knownAssets != null) _checkAssets(m, path, knownAssets, out);
      return out;
    }
    final AddonModuleType? t = e.moduleType(type);
    if (t == null) {
      out.add(AddonIssue('$path.type', 'engine ${e.id} menerima: ${e.moduleTypes.map((x) => '"${x.id}"').join(', ')} (sekarang "$type")'));
      return out;
    }
    t.check?.call(m, path, out);
    if (knownAssets != null) _checkAssets(m, path, knownAssets, out);
    return out;
  }

  /// Validasi daftar materi sekaligus (termasuk id ganda).
  static List<AddonIssue> validateAll(String? engineId, List<Map<String, dynamic>> modules, {Set<String>? knownAssets, Set<String> existingIds = const {}}) {
    final List<AddonIssue> out = <AddonIssue>[];
    final Set<String> ids = <String>{};
    for (int i = 0; i < modules.length; i++) {
      final String p = 'materi[$i]';
      out.addAll(validateModule(engineId, modules[i], path: p, knownAssets: knownAssets));
      final String id = '${modules[i]['id'] ?? ''}';
      if (id.isNotEmpty && !ids.add(id)) out.add(AddonIssue('$p.id', 'id "$id" dipakai lebih dari sekali dalam file'));
      if (existingIds.contains(id)) out.add(AddonIssue('$p.id', 'id "$id" sudah ada — akan MENIMPA materi lama', error: false));
    }
    // pintu tunggal: requires, sumber bank, jumlah skin
    if (engineId == 'play') AddonPlay.crossCheck(modules, out, existingIds: existingIds);
    // roadmap: syarat langkah, identitas kurikulum, dan langkah game
    if (engineId == 'roadmap') AddonRoadmap.crossCheck(modules, out, existingIds: existingIds);
    if (engineId == 'arena') AddonArena.crossCheck(modules, out);
    // petualangan: tantangan "ref" harus menunjuk materi yang ada
    for (int i = 0; i < modules.length; i++) {
      if ('${modules[i]['type']}' != 'adventure') continue;
      for (final ({String level, String ref}) r in AddonGameTypes.adventureRefs(modules[i])) {
        if (r.ref == '${modules[i]['id']}') {
          out.add(AddonIssue('materi[$i].levels', 'level "${r.level}" merujuk ke petualangan itu sendiri'));
        } else if (!ids.contains(r.ref)) {
          final bool exists = existingIds.contains(r.ref);
          out.add(AddonIssue('materi[$i].levels', exists
              ? 'level "${r.level}" memakai materi "${r.ref}" — pastikan materi itu AKTIF saat terbit'
              : 'level "${r.level}" merujuk materi "${r.ref}" yang tidak ada atau tidak aktif di addon ini', error: !exists));
        }
      }
    }
    return out;
  }

  static void _checkAssets(Map<String, dynamic> m, String p, Set<String> known, List<AddonIssue> out) {
    void walk(dynamic v, String path) {
      // path folder (diakhiri "/") = daftar unduhan per level, bukan satu file
      if (v is String && v.startsWith('assets/') && !v.endsWith('/') && !known.contains(v)) {
        out.add(AddonIssue(path, 'aset "$v" belum diunggah (tab Aset)', error: false));
      } else if (v is Map) {
        v.forEach((k, x) => walk(x, '$path.$k'));
      } else if (v is List) {
        for (int i = 0; i < v.length; i++) {
          walk(v[i], '$path[$i]');
        }
      }
    }

    walk(m, p);
  }

  /// Ringkasan singkat untuk daftar materi, mis. "12 kata".
  static String summary(String? engineId, Map<String, dynamic> m) {
    if (engineId == 'roadmap') return AddonRoadmap.summary(m);
    final AddonModuleType? t = AddonEngines.of(engineId)?.moduleType('${m['type']}');
    return t?.summary?.call(m) ?? '';
  }
}

// ============================================================================
// IMPORT
// ============================================================================
class AddonImportResult {
  final List<Map<String, dynamic>> modules;
  final Map<String, Uint8List> assets; // path relatif "assets/..." → byte
  final Map<String, dynamic>? manifest;
  const AddonImportResult({required this.modules, this.assets = const {}, this.manifest});
}

class AddonImport {
  static bool isZip(Uint8List b) => b.length > 3 && b[0] == 0x50 && b[1] == 0x4B;

  /// Terima: satu materi `{...}`, daftar materi `[{...}, ...]`, paket `{ "manifest", "modules" }`,
  /// atau zip berisi `manifest.json` / `content/*.json` / `*.json` + `assets/...`.
  static AddonImportResult parse(Uint8List bytes) {
    if (isZip(bytes)) return _zip(bytes);
    return fromJsonValue(jsonDecode(utf8.decode(bytes, allowMalformed: true)));
  }

  static AddonImportResult fromJsonValue(dynamic j) {
    if (j is List) return AddonImportResult(modules: _maps(j));
    if (j is Map) {
      final Map<String, dynamic> m = j.cast<String, dynamic>();
      if (m['modules'] is List) return AddonImportResult(modules: _maps(m['modules'] as List), manifest: (m['manifest'] as Map?)?.cast<String, dynamic>());
      // paket pintu tunggal utuh { manifest, content, games, skin } → dipecah jadi materi play_*
      if (AddonPlay.isPack(m)) return AddonImportResult(modules: AddonPlay.modulesFromPack(m), manifest: (m['manifest'] as Map?)?.cast<String, dynamic>());
      return AddonImportResult(modules: [m]);
    }
    throw const FormatException('JSON harus berupa objek { } atau daftar [ ]');
  }

  static List<Map<String, dynamic>> _maps(List l) => [for (final dynamic x in l) if (x is Map) x.cast<String, dynamic>()];

  static String _norm(String p) => p.replaceAll('\\', '/').replaceFirst(RegExp(r'^\./'), '').replaceFirst(RegExp(r'^/'), '');

  static AddonImportResult _zip(Uint8List bytes) {
    final Map<String, Uint8List> files = <String, Uint8List>{};
    for (final MapEntry<String, Uint8List> f in AddonZipReader.read(bytes).entries) {
      final String n = _norm(f.key);
      if (n.startsWith('__MACOSX/') || n.split('/').last.startsWith('.')) continue;
      files[n] = f.value;
    }
    // folder induk tunggal (mis. "paket/manifest.json")
    String root = '';
    final String man = files.keys.firstWhere((k) => k == 'manifest.json' || k.endsWith('/manifest.json'), orElse: () => '');
    if (man.isNotEmpty) root = man.substring(0, man.length - 'manifest.json'.length);
    final Map<String, Uint8List> rel = root.isEmpty ? files : {for (final MapEntry<String, Uint8List> e in files.entries) if (e.key.startsWith(root)) e.key.substring(root.length): e.value};

    final List<Map<String, dynamic>> modules = <Map<String, dynamic>>[];
    Map<String, dynamic>? manifest;
    void addJson(Uint8List b) {
      final AddonImportResult r = fromJsonValue(jsonDecode(utf8.decode(b, allowMalformed: true)));
      modules.addAll(r.modules);
    }

    if (rel.containsKey('manifest.json')) {
      manifest = (jsonDecode(utf8.decode(rel['manifest.json']!)) as Map).cast<String, dynamic>();
      for (final dynamic p in (manifest['modules'] as List? ?? const [])) {
        if (p is Map) {
          modules.add(p.cast<String, dynamic>());
        } else {
          final Uint8List? b = rel[_norm('$p')];
          if (b == null) throw FormatException('File materi "$p" tidak ada di zip');
          addJson(b);
        }
      }
    }
    if (modules.isEmpty) {
      // tanpa manifest: semua file .json di luar folder assets dianggap materi
      final List<String> keys = rel.keys.where((k) => k.endsWith('.json') && !k.startsWith('assets/') && k != 'manifest.json').toList()..sort();
      for (final String k in keys) {
        addJson(rel[k]!);
      }
    }
    final Map<String, Uint8List> assets = {for (final MapEntry<String, Uint8List> e in rel.entries) if (e.key.startsWith('assets/')) e.key: e.value};
    return AddonImportResult(modules: modules, assets: assets, manifest: manifest);
  }
}

// ============================================================================
// PAKET TERBIT
// ============================================================================
class AddonBundle {
  final Uint8List bytes;
  final String checksum;
  final int moduleCount;
  const AddonBundle(this.bytes, this.checksum, this.moduleCount);

  static AddonBundle build({
    required AddonModel addon,
    required String version,
    required List<Map<String, dynamic>> modules,
    Map<String, Map<String, dynamic>> assets = const {},
  }) {
    final AddonEngineSpec? e = AddonEngines.of(addon.engine);
    final Map<String, dynamic> pack = {
      'schema_version': 1,
      'manifest': {
        'id': addon.id,
        'engine': addon.engine,
        'engine_min_version': e?.version ?? addon.engineMinVersion,
        'version': version,
        'title': addon.title,
        'content_source': addon.contentSource,
        // Paket Materi: kepala layar paket di Skulhub
        if ((addon.subtitle ?? '').isNotEmpty) 'subtitle': addon.subtitle,
        if ((addon.subject ?? '').isNotEmpty) 'subject': addon.subject,
        if ((addon.subject ?? '').isNotEmpty) 'subject_label': addon.subjectLabel,
        'built_at': DateTime.now().toUtc().toIso8601String(),
      },
      'modules': modules,
      // pintu tunggal: aset yang hanya dipakai game ditandai "lazy" → diunduh per level
      'assets': addon.engine == 'play'
          ? AddonPlay.markLazy(modules, assets)
          : (addon.engine == 'roadmap' ? AddonRoadmap.markLazy(modules, assets) : assets),
    };
    final Uint8List b = Uint8List.fromList(utf8.encode(jsonEncode(pack)));
    return AddonBundle(b, sha256.convert(b).toString(), modules.length);
  }

  static String pretty(Object json) => const JsonEncoder.withIndent('  ').convert(json);

  static String contentTypeFor(String path) {
    final String p = path.toLowerCase();
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.jpg') || p.endsWith('.jpeg')) return 'image/jpeg';
    if (p.endsWith('.webp')) return 'image/webp';
    if (p.endsWith('.gif')) return 'image/gif';
    if (p.endsWith('.svg')) return 'image/svg+xml';
    if (p.endsWith('.mp3')) return 'audio/mpeg';
    if (p.endsWith('.wav')) return 'audio/wav';
    if (p.endsWith('.ogg')) return 'audio/ogg';
    if (p.endsWith('.glb')) return 'model/gltf-binary';
    if (p.endsWith('.gltf')) return 'model/gltf+json';
    if (p.endsWith('.geojson') || p.endsWith('.json')) return 'application/json';
    return 'application/octet-stream';
  }
}

// ============================================================================
// PEMBACA ZIP MANDIRI
// ZipDecoder bawaan package:archive 3.x gagal di web WebAssembly
// ("inflateBuffer requires html or io"). Pembaca ini hanya memakai Inflate
// murni-Dart, jadi jalan di Android, iOS, web JS, dan web WASM.
// Mendukung file tersimpan (stored) dan Deflate; zip64/sandi tidak.
// ============================================================================
class AddonZipReader {
  AddonZipReader._();

  static Map<String, Uint8List> read(Uint8List b) {
    if (b.length < 22) throw const FormatException('File zip kosong atau rusak');
    final ByteData d = ByteData.sublistView(b);
    int u16(int o) => d.getUint16(o, Endian.little);
    int u32(int o) => d.getUint32(o, Endian.little);

    // End Of Central Directory dicari dari belakang (komentar zip maks 65535 byte)
    int eocd = -1;
    final int stop = b.length - 22 - 65535;
    for (int i = b.length - 22; i >= 0 && i >= stop; i--) {
      if (u32(i) == 0x06054b50) {
        eocd = i;
        break;
      }
    }
    if (eocd < 0) throw const FormatException('File ini bukan zip atau zip-nya rusak');
    final int count = u16(eocd + 10);
    int p = u32(eocd + 16);
    if (count == 0xFFFF || p == 0xFFFFFFFF) throw const FormatException('Zip64 belum didukung, buat ulang zip dengan ukuran lebih kecil');

    final Map<String, Uint8List> out = <String, Uint8List>{};
    for (int k = 0; k < count; k++) {
      if (p + 46 > b.length || u32(p) != 0x02014b50) throw const FormatException('Daftar isi zip rusak');
      final int flags = u16(p + 8), method = u16(p + 10);
      final int csize = u32(p + 20);
      final int nlen = u16(p + 28), xlen = u16(p + 30), clen = u16(p + 32);
      final int local = u32(p + 42);
      final String name = utf8.decode(b.sublist(p + 46, p + 46 + nlen), allowMalformed: true);
      p += 46 + nlen + xlen + clen;
      if (name.endsWith('/')) continue; // folder
      if (flags & 1 != 0) throw FormatException('File "$name" di dalam zip memakai sandi');
      if (local + 30 > b.length || u32(local) != 0x04034b50) throw FormatException('Isi zip rusak di "$name"');
      final int start = local + 30 + u16(local + 26) + u16(local + 28);
      if (start + csize > b.length) throw FormatException('Isi zip terpotong di "$name"');
      final Uint8List raw = b.sublist(start, start + csize);
      if (method == 0) {
        out[name] = raw;
      } else if (method == 8) {
        out[name] = Uint8List.fromList(Inflate(raw).getBytes());
      } else {
        throw FormatException('Kompresi zip jenis $method tidak didukung ("$name"). Buat ulang zip dengan kompresi biasa (Deflate).');
      }
    }
    return out;
  }
}
