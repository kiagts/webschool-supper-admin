// ============================================================================
// PAKET MATERI (engine "roadmap") — satu paket berisi BANYAK BAB.
//   • Bab   : materi {"type": "roadmap_chapter", "id", "title", "objectives"}.
//             Nomor bab = urutannya di paket (tidak diketik).
//   • Langkah: materi dengan "engine" + "type" sendiri dan "chapter": id bab.
//             Satu bab boleh berisi engine yang berbeda-beda.
//   • Pendukung: play_content (bank soal) & play_skin (tampilan). Dengan
//             "chapter" → hanya untuk bab itu; tanpa "chapter" → seluruh paket.
// Kolom langkah: section, optional, requires, pass (0–100), mark ("auto"|"button").
// Harus sama dengan Skulhub (models/marketplace/addon/roadmap_format.dart).
// ============================================================================

import 'addon_engines.dart';
import 'addon_pack.dart';
import 'addon_play.dart';

class AddonRoadmap {
  /// Engine yang boleh dipakai sebagai langkah.
  static const Set<String> labEngines = {'physics_sim', 'chem_lab', 'bio_lab', 'math_graph', 'history_globe', 'english_grammar', 'dynamic_lab'};
  /// edu_games & english_vocab sudah dilebur ke "play".
  static const Set<String> stepEngines = {...labEngines, 'ecourse', 'tutorial', 'quiz_set', 'flashcard', 'play'};
  static const Set<String> shared = {'play_content', 'play_skin'};

  static String _s(dynamic v) => '${v ?? ''}'.trim();
  static List<String> _strs(dynamic v) => v is List ? [for (final dynamic x in v) if (_s(x).isNotEmpty) _s(x)] : (_s(v).isEmpty ? const [] : [_s(v)]);

  static const String chapterType = 'roadmap_chapter';

  static bool isStep(Map<String, dynamic> m) {
    final String t = _s(m['type']);
    return t != 'roadmap_info' && t != chapterType && !shared.contains(t) && m['step'] != false;
  }

  static bool isChapter(Map<String, dynamic> m) => _s(m['type']) == chapterType;

  // ------------------------------------------------------------------ bab
  static final AddonModuleType chapter = AddonModuleType(
    id: chapterType,
    label: 'Bab',
    description: 'Wadah materi. Nomor bab mengikuti urutan di paket. "objectives" = tujuan pembelajaran (opsional).',
    template: {'type': chapterType, 'id': 'bab_baru', 'title': 'Judul bab', 'objectives': <String>[]},
    summary: (m) {
      final int n = _strs(m['objectives']).length;
      return n == 0 ? '' : '$n tujuan';
    },
    check: (m, p, out) {
      if (_s(m['title']).isEmpty) out.add(AddonIssue('$p.title', 'judul bab wajib diisi'));
      if (m['objectives'] != null && m['objectives'] is! List) out.add(AddonIssue('$p.objectives', 'harus berupa daftar [ "...", "..." ]'));
    },
  );

  // ------------------------------------------------------------------ jenis materi
  static final AddonModuleType info = AddonModuleType(
    id: 'roadmap_info',
    label: 'Identitas kurikulum',
    description: 'Opsional (cadangan). Identitas bab kini diisi di form addon (Edit Addon); materi ini hanya dipakai bila form kosong.',
    template: {
      'type': 'roadmap_info',
      'id': 'info',
      'title': 'Identitas bab',
      'kurikulum': 'Kurikulum Merdeka',
      'mapel': 'Kimia',
      'kelas': '10',
      'fase': 'E',
      'semester': '2',
      'bab_no': '3',
      'bab': 'Asam dan Basa',
      'tujuan': ['Membedakan sifat larutan asam dan basa', 'Menentukan pH larutan dengan indikator'],
    },
    summary: (m) => [_s(m['mapel']), if (_s(m['kelas']).isNotEmpty) 'kelas ${_s(m['kelas'])}', if (_s(m['bab']).isNotEmpty) 'bab ${_s(m['bab_no'])} ${_s(m['bab'])}'.trim()].where((x) => x.isNotEmpty).join(' · '),
    check: (m, p, out) {
      if (_s(m['mapel']).isEmpty) out.add(AddonIssue('$p.mapel', 'mapel belum diisi', error: false));
      if (_s(m['bab']).isEmpty) out.add(AddonIssue('$p.bab', 'judul bab belum diisi', error: false));
      if (m['tujuan'] != null && m['tujuan'] is! List) out.add(AddonIssue('$p.tujuan', 'harus berupa daftar [ "...", "..." ]'));
    },
  );

  static final AddonModuleType labItem = AddonModuleType(
    id: 'lab_item',
    label: 'Langkah lab (percobaan bawaan)',
    description: 'Membuka satu percobaan bawaan lab, mis. Lab Kimia → "netralisasi". Selesai lewat tombol "Tandai selesai".',
    template: {'type': 'lab_item', 'id': 'lab_netralisasi', 'title': 'Lab: Asam–Basa & Netralisasi', 'engine': 'chem_lab', 'item': 'netralisasi', 'section': 'Praktik'},
    summary: (m) => '${AddonEngines.of(_s(m['engine']))?.name ?? _s(m['engine'])} · ${_s(m['item'])}',
    check: (m, p, out) {
      final String e = _s(m['engine']);
      if (!labEngines.contains(e)) {
        out.add(AddonIssue('$p.engine', 'langkah lab harus memakai engine lab: ${labEngines.join(', ')}'));
        return;
      }
      final String item = _s(m['item']);
      if (item.isEmpty) {
        out.add(AddonIssue('$p.item', 'isi id percobaan, mis. "netralisasi"'));
        return;
      }
      final AddonEngineSpec? spec = AddonEngines.of(e);
      if (spec != null && spec.builtinContents.isNotEmpty && !spec.builtinContents.any((b) => b.id == item)) {
        out.add(AddonIssue('$p.item', 'percobaan "$item" tidak ada di ${spec.name}', error: false));
      }
    },
  );

  /// Daftar jenis untuk editor (jenis per engine tetap diperiksa lewat [checkModule]).
  static List<AddonModuleType> get types {
    final List<AddonModuleType> out = [chapter, labItem];
    final Set<String> seen = {chapter.id, info.id, labItem.id};
    for (final AddonEngineSpec e in AddonEngines.all) {
      if (!stepEngines.contains(e.id)) continue;
      for (final AddonModuleType t in e.moduleTypes) {
        if (!seen.add(t.id)) continue;
        out.add(AddonModuleType(
          id: t.id,
          label: '${t.label} (${e.name})',
          description: t.description,
          template: {...t.template, 'engine': e.id, 'section': ''},
          summary: t.summary,
          check: t.check,
        ));
      }
    }
    return out;
  }

  static AddonModuleType? typeOf(String? id) {
    if (id == info.id) return info;
    for (final AddonModuleType t in types) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Jenis materi yang ditawarkan editor untuk [spec] (roadmap: semua engine langkah).
  static List<AddonModuleType> typesFor(AddonEngineSpec? spec) => spec?.id == 'roadmap' ? types : (spec?.moduleTypes ?? const []);

  // ------------------------------------------------------------------ validasi
  /// Satu materi roadmap: diperiksa menurut engine langkahnya.
  static void checkModule(Map<String, dynamic> m, String p, List<AddonIssue> out) {
    final String type = _s(m['type']);
    if (type == 'roadmap_info') {
      info.check?.call(m, p, out);
      return;
    }
    if (type == chapterType) {
      chapter.check?.call(m, p, out);
      return;
    }
    if (type == 'lab_item') {
      labItem.check?.call(m, p, out);
    } else {
      final String e = _s(m['engine']);
      if (e.isEmpty) {
        out.add(AddonIssue('$p.engine', 'wajib diisi: engine langkah ini (mis. "ecourse", "chem_lab", "play", "quiz_set")'));
        return;
      }
      if (!stepEngines.contains(e)) {
        out.add(AddonIssue('$p.engine', 'engine "$e" tidak bisa dipakai di roadmap (pilih: ${stepEngines.join(', ')})'));
        return;
      }
      final AddonEngineSpec? spec = AddonEngines.of(e);
      final AddonModuleType? t = spec?.moduleType(type);
      if (t == null) {
        out.add(AddonIssue('$p.type', 'engine $e menerima: ${spec?.moduleTypes.map((x) => '"${x.id}"').join(', ') ?? '-'} (sekarang "$type")'));
        return;
      }
      t.check?.call(m, p, out);
    }
    if (!isStep(m)) return;
    final dynamic pass = m['pass'];
    if (pass != null && (pass is! num || pass < 0 || pass > 100)) out.add(AddonIssue('$p.pass', 'nilai lulus harus angka 0–100'));
    final String mark = _s(m['mark']);
    if (mark.isNotEmpty && mark != 'auto' && mark != 'button') out.add(AddonIssue('$p.mark', 'isi "auto" atau "button"'));
    if (m['requires'] != null && m['requires'] is! List && m['requires'] is! String) out.add(AddonIssue('$p.requires', 'isi id langkah atau daftar id'));
  }

  static String summary(Map<String, dynamic> m) {
    final String type = _s(m['type']);
    if (type == 'roadmap_info') return info.summary?.call(m) ?? '';
    if (type == chapterType) return chapter.summary?.call(m) ?? '';
    if (type == 'lab_item') return labItem.summary?.call(m) ?? '';
    final AddonEngineSpec? spec = AddonEngines.of(_s(m['engine']));
    final String s = spec?.moduleType(type)?.summary?.call(m) ?? '';
    return [spec?.name ?? _s(m['engine']), if (s.isNotEmpty) s, if (m['optional'] == true) 'bonus', if (_s(m['section']).isNotEmpty) _s(m['section'])].join(' · ');
  }

  /// Pemeriksaan lintas materi: bab, syarat langkah, dan langkah game (bank & sumber) per bab.
  static void crossCheck(List<Map<String, dynamic>> modules, List<AddonIssue> out, {Set<String> existingIds = const {}}) {
    final Set<String> stepIds = {for (final Map<String, dynamic> m in modules) if (isStep(m)) _s(m['id'])};
    final List<String> chapters = [for (final Map<String, dynamic> m in modules) if (isChapter(m)) _s(m['id'])];
    final Map<String, int> perChapter = {for (final String c in chapters) c: 0};
    int steps = 0;
    for (int i = 0; i < modules.length; i++) {
      final Map<String, dynamic> m = modules[i];
      final String ch = _s(m['chapter']);
      if (ch.isNotEmpty && !chapters.contains(ch) && !isChapter(m)) {
        out.add(AddonIssue('materi[$i].chapter', 'bab "$ch" tidak ada (atau nonaktif) — materi ini tidak akan tampil'));
      }
      if (!isStep(m)) continue;
      steps++;
      if (chapters.isNotEmpty && ch.isEmpty) out.add(AddonIssue('materi[$i]', '"${_s(m['title'])}" belum masuk bab mana pun — tidak tampil di Skulhub', error: false));
      if (perChapter.containsKey(ch)) perChapter[ch] = perChapter[ch]! + 1;
      for (final String r in _strs(m['requires'])) {
        if (r == _s(m['id'])) out.add(AddonIssue('materi[$i].requires', 'langkah tidak boleh mensyaratkan dirinya sendiri'));
        if (!stepIds.contains(r)) {
          final bool exists = existingIds.contains(r);
          out.add(AddonIssue('materi[$i].requires', exists ? 'syarat "$r" ada di materi lain — pastikan AKTIF saat terbit' : 'syarat "$r" tidak ada di paket ini', error: !exists));
        }
      }
    }
    if (steps == 0 && existingIds.isEmpty) out.add(const AddonIssue('materi', 'paket belum berisi materi', error: false));
    perChapter.forEach((c, n) {
      if (n == 0) out.add(AddonIssue('bab $c', 'bab ini belum berisi materi', error: false));
    });
    // game: bank & sumber diperiksa per bab (bank tanpa "chapter" berlaku untuk semua bab)
    final List<String> scopes = chapters.isEmpty ? const [''] : ['', ...chapters];
    for (final String sc in scopes) {
      final List<Map<String, dynamic>> play = [
        for (final Map<String, dynamic> m in modules)
          if ((_s(m['engine']) == 'play' || shared.contains(_s(m['type']))) && (_s(m['chapter']) == sc || (sc.isNotEmpty && _s(m['chapter']).isEmpty && shared.contains(_s(m['type'])))))
            Map<String, dynamic>.from(m)..remove('requires'),
      ];
      if (!play.any((m) => _s(m['type']) == 'play_game')) continue;
      final List<AddonIssue> sub = <AddonIssue>[];
      AddonPlay.crossCheck(play, sub, existingIds: existingIds);
      for (final AddonIssue x in sub) {
        out.add(AddonIssue('${sc.isEmpty ? 'game' : 'bab $sc'}: ${x.path}', x.message, error: x.error));
      }
    }
  }

  /// Aset: tampilan & bank ikut terunduh saat Pasang; aset langkah diunduh saat langkah dibuka.
  static Map<String, Map<String, dynamic>> markLazy(List<Map<String, dynamic>> modules, Map<String, Map<String, dynamic>> assets) {
    final Set<String> eager = <String>{};
    final Map<String, Set<String>> byStep = <String, Set<String>>{};
    void walk(dynamic v, void Function(String) f) {
      if (v is String && v.startsWith('assets/')) {
        f(v);
      } else if (v is Map) {
        v.values.forEach((x) => walk(x, f));
      } else if (v is List) {
        v.forEach((x) => walk(x, f));
      }
    }

    for (final Map<String, dynamic> m in modules) {
      final String type = _s(m['type']);
      if (type == 'roadmap_info' || type == chapterType || type == 'play_skin' || (type == 'play_content' && m['lazy'] != true)) {
        walk(m, eager.add);
      } else {
        walk(m, (a) => (byStep[a] ??= <String>{}).add(_s(m['id'])));
      }
    }
    return {
      for (final MapEntry<String, Map<String, dynamic>> e in assets.entries)
        e.key: {
          ...e.value,
          if (!eager.contains(e.key)) 'lazy': true,
          if (!eager.contains(e.key) && (byStep[e.key]?.length ?? 0) == 1) 'group': byStep[e.key]!.first,
        },
    };
  }
}
