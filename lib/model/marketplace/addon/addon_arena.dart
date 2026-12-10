// ============================================================================
// ARENA (engine "arena") — ajang bertanding siswa. Harus sama dengan Skulhub
// (models/marketplace/addon/arena_format.dart).
//   • Set soal   : {"type": "arena_set", "id", "title", "questions": [
//                    {"q", "options": [2–4], "answer": indeks, "explanation"?, "image"?}]}
//   • Pengaturan : {"type": "arena_settings", "id": "pengaturan", "modes": [...],
//                    "count", "seconds", "bot", "max_players", "points"}  (cukup satu)
// ============================================================================

import 'addon_engines.dart';
import 'addon_pack.dart';

class AddonArenaMode {
  final String id, label, blurb;
  final bool online;
  const AddonArenaMode(this.id, this.label, this.blurb, {this.online = true});
}

class AddonArena {
  static const List<AddonArenaMode> modes = [
    AddonArenaMode('duel_local', 'Duel Satu Layar', '2 siswa di satu HP/tablet, tanpa internet', online: false),
    AddonArenaMode('bot', 'Lawan Komputer', 'Melawan bot mudah/sedang/sulit, tanpa internet', online: false),
    AddonArenaMode('duel_online', 'Duel Online', 'Cari lawan acak, tantang teman lewat PIN, atau lawan komputer bila tidak ada lawan'),
    AddonArenaMode('live', 'Kuis Langsung', 'Dipandu host, sampai 100 pemain lewat PIN'),
    AddonArenaMode('survival', 'Bertahan Hidup', 'Salah jawab langsung tersingkir'),
    AddonArenaMode('race', 'Balapan', 'Siapa paling cepat & paling banyak benar; salah = beku 2 detik'),
    AddonArenaMode('cc', 'Cerdas Cermat', 'Beregu dengan bel; host bisa mengubah nilai'),
  ];
  static List<String> get modeIds => modes.map((m) => m.id).toList();
  static const List<String> botLevels = ['mudah', 'sedang', 'sulit'];

  static String _s(dynamic v) => '${v ?? ''}'.trim();
  static List<Map<String, dynamic>> _maps(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (x is Map) x.cast<String, dynamic>()];
  static List<String> _strs(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (_s(x).isNotEmpty) _s(x)];

  // ------------------------------------------------------------------ set soal
  static final AddonModuleType set = AddonModuleType(
    id: 'arena_set',
    label: 'Set Soal',
    description: 'Kumpulan soal pilihan ganda untuk bertanding. "answer" = indeks pilihan benar (mulai 0). Minimal 5 soal; makin banyak makin jarang berulang.',
    template: {
      'type': 'arena_set',
      'id': 'set_baru',
      'title': 'Judul set soal',
      'questions': [
        {'q': 'Ibu kota Indonesia adalah …', 'options': ['Jakarta', 'Bandung', 'Surabaya', 'Medan'], 'answer': 0, 'explanation': 'Ibu kota Indonesia: Jakarta.'},
        {'q': '7 × 8 = …', 'options': ['54', '56', '58', '64'], 'answer': 1},
      ],
    },
    summary: (m) => '${_maps(m['questions']).length} soal',
    check: (m, p, out) {
      final List<Map<String, dynamic>> qs = _maps(m['questions']);
      if (m['questions'] is! List) {
        out.add(AddonIssue('$p.questions', 'harus berupa daftar soal [ {...}, {...} ]'));
        return;
      }
      if (qs.length < 5) out.add(AddonIssue('$p.questions', 'minimal 5 soal (sekarang ${qs.length})', error: qs.isEmpty));
      final Set<String> seen = <String>{};
      for (int i = 0; i < qs.length; i++) {
        final Map<String, dynamic> q = qs[i];
        final String qp = '$p.questions[$i]';
        final String text = _s(q['q']);
        if (text.isEmpty) out.add(AddonIssue('$qp.q', 'pertanyaan wajib diisi'));
        if (!seen.add(text.toLowerCase())) out.add(AddonIssue('$qp.q', 'soal ini sudah ada di set yang sama', error: false));
        final List<String> o = _strs(q['options']);
        if (o.length < 2 || o.length > 4) out.add(AddonIssue('$qp.options', 'isi 2–4 pilihan (sekarang ${o.length})'));
        if (o.toSet().length != o.length) out.add(AddonIssue('$qp.options', 'ada pilihan kembar'));
        final dynamic a = q['answer'];
        final bool ok = a is num ? a >= 0 && a < o.length : o.contains(_s(a));
        if (!ok) out.add(AddonIssue('$qp.answer', 'isi indeks pilihan yang benar (0–${o.length - 1})'));
      }
    },
  );

  // ------------------------------------------------------------------ pengaturan
  static Map<String, dynamic> defaultSettings() => {
        'type': 'arena_settings',
        'id': 'pengaturan',
        'title': 'Pengaturan Arena',
        'modes': modeIds,
        'count': 10,
        'seconds': 15,
        'bot': 'sedang',
        'max_players': 100,
        'points': true,
      };

  static final AddonModuleType settings = AddonModuleType(
    id: 'arena_settings',
    label: 'Pengaturan Arena',
    description: 'Mode yang aktif, jumlah soal & waktu bawaan, tingkat lawan komputer, maksimal pemain, dan poin papan peringkat. Cukup satu.',
    template: defaultSettings(),
    summary: (m) => '${_strs(m['modes']).length} mode · ${m['count'] ?? 10} soal · ${m['seconds'] ?? 15} dtk',
    check: (m, p, out) {
      final List<String> ms = _strs(m['modes']);
      if (ms.isEmpty) out.add(AddonIssue('$p.modes', 'aktifkan minimal satu mode'));
      for (final String x in ms) {
        if (!modeIds.contains(x)) out.add(AddonIssue('$p.modes', 'mode "$x" tidak dikenal (${modeIds.join(', ')})'));
      }
      final dynamic c = m['count'], s = m['seconds'], mx = m['max_players'];
      if (c != null && (c is! num || c < 3 || c > 50)) out.add(AddonIssue('$p.count', 'jumlah soal 3–50'));
      if (s != null && (s is! num || s < 5 || s > 120)) out.add(AddonIssue('$p.seconds', 'waktu per soal 5–120 detik'));
      if (mx != null && (mx is! num || mx < 2 || mx > 100)) out.add(AddonIssue('$p.max_players', 'maksimal pemain 2–100'));
      if (m['bot'] != null && !botLevels.contains(_s(m['bot']))) out.add(AddonIssue('$p.bot', 'pilih: ${botLevels.join(', ')}'));
    },
  );

  /// Pemeriksaan lintas materi.
  static void crossCheck(List<Map<String, dynamic>> modules, List<AddonIssue> out) {
    final List<Map<String, dynamic>> sets = modules.where((m) => m['type'] == 'arena_set').toList();
    final int nSettings = modules.where((m) => m['type'] == 'arena_settings').length;
    if (sets.isEmpty) out.add(const AddonIssue('materi', 'Arena belum punya set soal'));
    if (nSettings > 1) out.add(const AddonIssue('materi', 'pengaturan Arena lebih dari satu — hanya yang pertama dipakai', error: false));
    // soal yang sama di set berbeda → bisa terasa berulang saat bermain "semua set"
    final Map<String, String> where = <String, String>{};
    for (final Map<String, dynamic> s in sets) {
      for (final Map<String, dynamic> q in _maps(s['questions'])) {
        final String k = _s(q['q']).toLowerCase();
        if (k.isEmpty) continue;
        final String? prev = where[k];
        if (prev != null && prev != _s(s['id'])) {
          out.add(AddonIssue('set ${s['id']}', 'soal "${_s(q['q'])}" juga ada di set "$prev"', error: false));
        } else {
          where[k] = _s(s['id']);
        }
      }
    }
  }
}
