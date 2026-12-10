// ============================================================================
// JENIS MATERI ENGINE "edu_games" (GAME EDUKASI) — 20 game + daftar kata
// Template, aturan validasi, dan ringkasan. HARUS sesuai dengan engine
// lib/features/explore/addon/engines/games/ di Skulhub.
// (File ini dibuat dari satu sumber bersama contoh_materi/game_edukasi_lengkap.json)
// ============================================================================

import 'dart:math' as math;

import 'addon_engines.dart';
import 'addon_pack.dart';
import 'crossword_layout.dart';

class AddonGameTypes {
  static const Set<String> wordGames = {'crossword', 'word_search', 'scramble', 'guess_word'};

  /// Jenis game yang boleh dipakai sebagai tantangan petualangan.
  static Set<String> get challengeGames => {for (final AddonModuleType t in all) if (t.id != 'adventure' && t.id != 'word_list') t.id};

  static AddonModuleType? of(String id) {
    for (final AddonModuleType t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------------------------------------------------------------- bantu
  static String _s(dynamic v) => '${v ?? ''}'.trim();
  static int _int(dynamic v, int d) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? d;
  static int _len(dynamic v) => v is List ? v.length : 0;
  static List<Map<String, dynamic>> _maps(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (x is Map) x.cast<String, dynamic>()];
  static List<String> _strs(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (x != null && '$x'.trim().isNotEmpty) '$x'.trim()];
  static List<dynamic> _wordList(dynamic v) => v is List ? v : const [];
  static String _answer(dynamic w) => w is Map ? _s(w['answer'] ?? w['word']) : _s(w);
  static String _letters(dynamic w) => CrosswordLayout.clean(_answer(w));

  static void _words(Map<String, dynamic> m, String p, List<AddonIssue> out, {bool needClue = false, int min = 1}) {
    final List<dynamic> l = _wordList(m['words']);
    if (l.length < min) {
      out.add(AddonIssue('$p.words', min > 1 ? 'minimal $min kata' : 'wajib berisi daftar kata'));
      return;
    }
    final Set<String> seen = <String>{};
    for (int i = 0; i < l.length; i++) {
      final String a = _answer(l[i]);
      final String wp = '$p.words[$i]';
      if (a.isEmpty) {
        out.add(AddonIssue(wp, 'isi "answer"'));
        continue;
      }
      if (_letters(l[i]).length < 2) out.add(AddonIssue('$wp.answer', 'minimal 2 huruf/angka'));
      if (needClue && (l[i] is! Map || (_s(l[i]['clue']).isEmpty && _s(l[i]['image']).isEmpty))) out.add(AddonIssue('$wp.clue', 'sebaiknya diberi petunjuk (clue) atau gambar', error: false));
      if (!seen.add(_letters(l[i]))) out.add(AddonIssue('$wp.answer', 'kata "$a" ganda', error: false));
    }
  }

  /// Cek apakah semua kata TTS bisa disusun (algoritma sama dengan Skulhub).
  static void _crosswordFit(Map<String, dynamic> m, String p, List<AddonIssue> out, {bool warnOnly = false}) {
    final List<dynamic> l = _wordList(m['words']);
    if (l.length < 2) return;
    final List<String> answers = l.map(_answer).toList();
    final bool manual = l.every((w) => w is Map && w['row'] is int && w['col'] is int && w['dir'] is String);
    final CwLayout lay = CrosswordLayout.build(
      answers,
      manual: manual ? [for (final dynamic w in l) (row: w['row'] as int, col: w['col'] as int, across: const {'across', 'mendatar', 'h'}.contains('${w['dir']}'.toLowerCase()))] : null,
    );
    for (final String c in lay.conflicts) {
      out.add(AddonIssue('$p.words', c));
    }
    if (lay.unplaced.isNotEmpty) {
      final String names = lay.unplaced.map((i) => '"${answers[i]}"').join(', ');
      out.add(AddonIssue('$p.words', 'TTS: $names tidak bisa disilangkan dan tidak akan muncul. Tambahkan kata lain yang berbagi huruf.', error: !warnOnly && lay.placed.length < 2));
    }
    if (lay.rows > 0) out.add(AddonIssue('$p.words', 'TTS tersusun ${lay.placed.length} kata · kotak ${lay.rows}×${lay.cols} · ${lay.intersections} persilangan', error: false));
  }

  static void _pairs(Map<String, dynamic> m, String p, List<AddonIssue> out, String a, String b, {int min = 2}) {
    final List<Map<String, dynamic>> l = _maps(m['pairs']);
    if (l.length < min) out.add(AddonIssue('$p.pairs', 'minimal $min pasangan'));
    for (int i = 0; i < l.length; i++) {
      if (_s(l[i][a]).isEmpty || _s(l[i][b]).isEmpty) out.add(AddonIssue('$p.pairs[$i]', 'isi "$a" dan "$b"'));
    }
  }

  static void _question(dynamic q, String qp, List<AddonIssue> out) {
    if (q is! Map) {
      out.add(AddonIssue(qp, 'harus berupa objek { "q", "options", "answer" }'));
      return;
    }
    if (_s(q['q']).isEmpty) out.add(AddonIssue('$qp.q', 'teks soal wajib diisi'));
    final dynamic opts = q['options'];
    if (opts is! List || opts.length < 2) {
      out.add(AddonIssue('$qp.options', 'minimal 2 pilihan jawaban'));
      return;
    }
    final dynamic ans = q['answer'];
    if (ans is! int || ans < 0 || ans >= opts.length) out.add(AddonIssue('$qp.answer', 'harus angka 0–${opts.length - 1} (indeks jawaban benar)'));
  }

  static void _questions(Map<String, dynamic> m, String p, List<AddonIssue> out, {int min = 1}) {
    final dynamic qs = m['questions'];
    if (qs is! List || qs.length < min) {
      out.add(AddonIssue('$p.questions', min > 1 ? 'minimal $min soal' : 'wajib berisi daftar soal'));
      return;
    }
    for (int i = 0; i < qs.length; i++) {
      _question(qs[i], '$p.questions[$i]', out);
    }
  }

  static void _adventure(Map<String, dynamic> m, String p, List<AddonIssue> out) {
    final List<Map<String, dynamic>> lv = _maps(m['levels']);
    if (lv.isEmpty) {
      out.add(AddonIssue('$p.levels', 'wajib berisi daftar level'));
      return;
    }
    final List<String> ids = [for (int i = 0; i < lv.length; i++) _s(lv[i]['id']).isEmpty ? 'l${i + 1}' : _s(lv[i]['id'])];
    final Set<String> seen = <String>{};
    for (int i = 0; i < lv.length; i++) {
      final Map<String, dynamic> l = lv[i];
      final String lp = '$p.levels[$i]';
      if (!seen.add(ids[i])) out.add(AddonIssue('$lp.id', 'id level "${ids[i]}" ganda'));
      if (_s(l['title']).isEmpty) out.add(AddonIssue('$lp.title', 'sebaiknya diberi judul', error: false));
      for (final Map<String, dynamic> s in [..._maps(l['story']), ..._maps(l['outro'])]) {
        if (_s(s['text']).isEmpty) out.add(AddonIssue('$lp.story', 'setiap dialog butuh "text"'));
      }
      for (final String n in _strs(l['next'])) {
        if (!ids.contains(n)) out.add(AddonIssue('$lp.next', 'level "$n" tidak ada'));
      }
      final List<Map<String, dynamic>> ch = _maps(l['choices']);
      for (int k = 0; k < ch.length; k++) {
        if (_s(ch[k]['text']).isEmpty) out.add(AddonIssue('$lp.choices[$k].text', 'wajib diisi'));
        if (!ids.contains(_s(ch[k]['goto']))) out.add(AddonIssue('$lp.choices[$k].goto', 'level "${_s(ch[k]['goto'])}" tidak ada'));
      }
      final dynamic c = l['challenge'];
      if (c == null) continue;
      if (c is! Map) {
        out.add(AddonIssue('$lp.challenge', 'format { "game": "...", "ref": "id_materi" } atau isi game langsung'));
        continue;
      }
      final Map<String, dynamic> cm = c.cast<String, dynamic>();
      final String game = _s(cm['game']);
      final String ref = _s(cm['ref']);
      if (ref.isNotEmpty) {
        if (game.isNotEmpty && !challengeGames.contains(game)) out.add(AddonIssue('$lp.challenge.game', '"$game" tidak bisa dipakai sebagai tantangan'));
        continue; // rujukan dicek lintas materi di AddonValidator.validateAll
      }
      final AddonModuleType? t = game.isEmpty ? null : of(game);
      if (t == null || !challengeGames.contains(game)) {
        out.add(AddonIssue('$lp.challenge.game', 'isi jenis game: ${challengeGames.join(', ')}'));
        continue;
      }
      t.check?.call(cm, '$lp.challenge', out);
    }
    final int pass = lv.fold<int>(0, (s, l) => math.max(s, _int(l['pass_stars'], 1)));
    if (pass > 3) out.add(AddonIssue('$p.levels', 'pass_stars maksimal 3'));
  }

  /// Rujukan tantangan petualangan ke materi lain (untuk validasi lintas materi).
  static List<({String level, String ref})> adventureRefs(Map<String, dynamic> m) => [
        for (final Map<String, dynamic> l in _maps(m['levels']))
          if (l['challenge'] is Map && _s((l['challenge'] as Map)['ref']).isNotEmpty) (level: _s(l['id']), ref: _s((l['challenge'] as Map)['ref'])),
      ];

  // ---------------------------------------------------------------- daftar jenis
  static final List<AddonModuleType> all = [
    AddonModuleType(
      id: 'word_list',
      label: 'Daftar kata (banyak game)',
      description: 'Satu daftar jawaban + petunjuk dimainkan sebagai beberapa game sekaligus lewat "play_as": crossword, word_search, scramble, guess_word.',
      template: {
        'type': 'word_list',
        'id': 'kosakata_tata_surya',
        'title': 'Kosakata Tata Surya',
        'difficulty': 'mudah',
        'emoji': '🪐',
        'play_as': ['crossword', 'word_search', 'scramble', 'guess_word'],
        'words': [
          {'answer': 'MERKURIUS', 'clue': 'Planet terdekat dengan Matahari'},
          {'answer': 'VENUS', 'clue': 'Planet terpanas, sering disebut bintang kejora'},
          {'answer': 'BUMI', 'clue': 'Satu-satunya planet yang diketahui memiliki kehidupan'},
          {'answer': 'MARS', 'clue': 'Planet merah'},
        ],
      },
      summary: (m) => '${_len(m['words'])} kata · ${_strs(m['play_as']).isEmpty ? 4 : _strs(m['play_as']).length} game',
      check: (m, p, out) {
        _words(m, p, out, needClue: true);
        for (final String g in _strs(m['play_as'])) {
          if (!wordGames.contains(g)) out.add(AddonIssue('$p.play_as', '"$g" bukan game kata (pilih: ${wordGames.join(', ')})'));
        }
        _crosswordFit(m, p, out, warnOnly: true);
      },
    ),
    AddonModuleType(
      id: 'crossword',
      label: 'TTS interaktif',
      description: 'Teka-teki silang. Cukup isi jawaban + petunjuk — kotak disusun OTOMATIS. Opsional per kata: row, col, dir ("across"/"down") untuk pola manual; hints = jumlah bantuan.',
      template: {
        'type': 'crossword',
        'id': 'tts_proklamasi',
        'title': 'TTS Proklamasi Kemerdekaan',
        'difficulty': 'sedang',
        'time_limit': 600,
        'hints': 3,
        'instructions': 'Ketuk kotak lalu ketik jawaban. Ketuk kotak yang sama untuk ganti arah mendatar/menurun.',
        'words': [
          {'answer': 'SOEKARNO', 'clue': 'Tokoh yang membacakan teks proklamasi'},
          {'answer': 'HATTA', 'clue': 'Wakil presiden pertama Indonesia'},
          {'answer': 'RENGASDENGKLOK', 'clue': 'Tempat Soekarno-Hatta "diamankan" para pemuda'},
          {'answer': 'FATMAWATI', 'clue': 'Penjahit bendera pusaka Merah Putih'},
          {'answer': 'SAYUTI MELIK', 'clue': 'Pengetik naskah proklamasi'},
          {'answer': 'JAKARTA', 'clue': 'Kota tempat proklamasi dibacakan'},
        ],
      },
      summary: (m) => '${_len(m['words'])} kata',
      check: (m, p, out) {
        _words(m, p, out, needClue: true, min: 2);
        _crosswordFit(m, p, out);
      },
    ),
    AddonModuleType(
      id: 'word_search',
      label: 'Cari kata',
      description: 'Kotak huruf berisi kata tersembunyi. directions: across, down, diagonal, reverse. clues_only: true = yang ditampilkan petunjuknya saja.',
      template: {
        'type': 'word_search',
        'id': 'cari_kata_organ_tubuh',
        'title': 'Cari Kata: Organ Tubuh',
        'difficulty': 'mudah',
        'time_limit': 300,
        'size': 11,
        'directions': ['across', 'down', 'diagonal'],
        'clues_only': false,
        'words': ['JANTUNG', 'PARU', 'HATI', 'GINJAL'],
      },
      summary: (m) => '${_len(m['words'])} kata',
      check: (m, p, out) {
        _words(m, p, out);
        final int size = _int(m['size'], 0);
        final int longest = _wordList(m['words']).fold<int>(0, (s, w) => math.max(s, _letters(w).length));
        if (size > 0 && longest > size) out.add(AddonIssue('$p.size', 'kata terpanjang ($longest huruf) melebihi ukuran kotak $size'));
        for (final String d in _strs(m['directions'])) {
          if (!const {'across', 'down', 'diagonal', 'reverse'}.contains(d)) out.add(AddonIssue('$p.directions', 'arah "$d" tidak dikenal (across, down, diagonal, reverse)'));
        }
      },
    ),
    AddonModuleType(
      id: 'scramble',
      label: 'Susun huruf',
      description: 'Huruf acak disusun menjadi kata. Petunjuk boleh teks/emoji/gambar.',
      template: {
        'type': 'scramble',
        'id': 'susun_huruf_buah',
        'title': 'Susun Huruf: Fruits',
        'difficulty': 'mudah',
        'words': [
          {'answer': 'APPLE', 'clue': 'apel', 'image': '🍎'},
          {'answer': 'BANANA', 'clue': 'pisang', 'image': '🍌'},
          {'answer': 'ORANGE', 'clue': 'jeruk', 'image': '🍊'},
          {'answer': 'GRAPE', 'clue': 'anggur', 'image': '🍇'},
        ],
      },
      summary: (m) => '${_len(m['words'])} kata',
      check: (m, p, out) {
        _words(m, p, out);
      },
    ),
    AddonModuleType(
      id: 'guess_word',
      label: 'Tebak kata (balon)',
      description: 'Tebak huruf satu per satu; tiap salah satu balon pecah. max_wrong = jumlah balon (3–10).',
      template: {
        'type': 'guess_word',
        'id': 'tebak_kata_profesi',
        'title': 'Tebak Kata: Profesi',
        'difficulty': 'mudah',
        'max_wrong': 6,
        'words': [
          {'answer': 'DOKTER', 'clue': 'Memeriksa dan mengobati orang sakit'},
          {'answer': 'PILOT', 'clue': 'Menerbangkan pesawat'},
          {'answer': 'ARSITEK', 'clue': 'Merancang bangunan'},
          {'answer': 'PETANI', 'clue': 'Menanam padi di sawah'},
        ],
      },
      summary: (m) => '${_len(m['words'])} kata',
      check: (m, p, out) {
        _words(m, p, out, needClue: true);
      },
    ),
    AddonModuleType(
      id: 'fill_blank',
      label: 'Isi rumpang',
      description: 'Kalimat dengan bagian kosong di dalam [ ]. Jawaban alternatif dipisah "|", mis. [CO2|karbon dioksida]. mode: "choose" (pilih kata) atau "type" (ketik).',
      template: {
        'type': 'fill_blank',
        'id': 'isi_rumpang_fotosintesis',
        'title': 'Isi Rumpang: Fotosintesis',
        'difficulty': 'sedang',
        'mode': 'choose',
        'distractors': ['nitrogen', 'akar', 'malam hari'],
        'sentences': [
          {'text': 'Fotosintesis terjadi di bagian sel yang disebut [kloroplas].'},
          {'text': 'Zat hijau daun bernama [klorofil] menyerap cahaya [matahari].'},
          {'text': 'Bahan fotosintesis adalah air dan [karbon dioksida|CO2].', 'explanation': 'CO₂ masuk melalui stomata.'},
          {'text': 'Hasil fotosintesis berupa [glukosa] dan [oksigen].'},
        ],
      },
      summary: (m) => '${_len(m['sentences'])} kalimat',
      check: (m, p, out) {
        final List<Map<String, dynamic>> l = _maps(m['sentences']);
        if (l.isEmpty) out.add(AddonIssue('$p.sentences', 'wajib berisi daftar kalimat'));
        for (int i = 0; i < l.length; i++) {
          final String t = _s(l[i]['text']);
          if (!RegExp(r'\[[^\]]+\]').hasMatch(t)) out.add(AddonIssue('$p.sentences[$i].text', 'tandai bagian kosong dengan [ ], mis. "Ibu kota RI adalah [Jakarta]."'));
        }
        final String mode = _s(m['mode']);
        if (mode.isNotEmpty && mode != 'choose' && mode != 'type') out.add(AddonIssue('$p.mode', 'isi "choose" atau "type"'));
      },
    ),
    AddonModuleType(
      id: 'matching',
      label: 'Pasangkan',
      description: 'Pasangan kiri ↔ kanan (teks, emoji, atau gambar "assets/...").',
      template: {
        'type': 'matching',
        'id': 'pasangkan_ibu_kota',
        'title': 'Pasangkan Provinsi & Ibu Kota',
        'difficulty': 'mudah',
        'pairs': [
          {'left': 'Jawa Timur', 'right': 'Surabaya'},
          {'left': 'Jawa Barat', 'right': 'Bandung'},
          {'left': 'Sumatera Utara', 'right': 'Medan'},
          {'left': 'Sulawesi Selatan', 'right': 'Makassar'},
        ],
      },
      summary: (m) => '${_len(m['pairs'])} pasangan',
      check: (m, p, out) {
        _pairs(m, p, out, 'left', 'right', min: 2);
      },
    ),
    AddonModuleType(
      id: 'sequence',
      label: 'Urutkan',
      description: 'Item ditulis dalam URUTAN BENAR — aplikasi mengacaknya. Bisa satu "items" atau beberapa "rounds".',
      template: {
        'type': 'sequence',
        'id': 'urutkan_proses_ipa',
        'title': 'Urutkan Proses IPA',
        'difficulty': 'sedang',
        'rounds': [
          {
            'prompt': 'Urutkan tahapan mitosis',
            'top_label': 'awal',
            'bottom_label': 'akhir',
            'items': ['Profase', 'Metafase', 'Anafase', 'Telofase'],
            'explanation': 'Ingat singkatan PMAT: Profase–Metafase–Anafase–Telofase.',
          },
          {
            'prompt': 'Urutkan siklus air',
            'items': ['Evaporasi (penguapan)', 'Kondensasi (pengembunan)', 'Presipitasi (hujan)', 'Infiltrasi (peresapan)'],
          },
        ],
      },
      summary: (m) => '${_len(m['rounds']) > 0 ? '${_len(m['rounds'])} ronde' : '${_len(m['items'])} item'}',
      check: (m, p, out) {
        final List<Map<String, dynamic>> r = _maps(m['rounds']);
        final List<Map<String, dynamic>> rounds = r.isNotEmpty ? r : [m];
        for (int i = 0; i < rounds.length; i++) {
          if (_len(rounds[i]['items']) < 2) out.add(AddonIssue(r.isNotEmpty ? '$p.rounds[$i].items' : '$p.items', 'minimal 2 item, ditulis dalam urutan yang benar'));
        }
      },
    ),
    AddonModuleType(
      id: 'categorize',
      label: 'Kelompokkan',
      description: 'Kategori berisi item; siswa menyeret kartu ke keranjang yang benar. color opsional (#RRGGBB).',
      template: {
        'type': 'categorize',
        'id': 'kelompokkan_hewan',
        'title': 'Kelompokkan Jenis Makanan Hewan',
        'difficulty': 'mudah',
        'prompt': 'Seret hewan ke kelompok makanannya',
        'categories': [
          {'name': 'Herbivora', 'icon': '🌿', 'color': '#22A06B', 'items': ['🐄 Sapi', '🐐 Kambing', '🦒 Jerapah']},
          {'name': 'Karnivora', 'icon': '🥩', 'color': '#E5484D', 'items': ['🐅 Harimau', '🦈 Hiu', '🦅 Elang']},
          {'name': 'Omnivora', 'icon': '🍽️', 'color': '#F5A524', 'items': ['🐻 Beruang', '🐔 Ayam', '🐒 Monyet']},
        ],
      },
      summary: (m) => '${_len(m['categories'])} kelompok',
      check: (m, p, out) {
        final List<Map<String, dynamic>> c = _maps(m['categories']);
        if (c.length < 2) out.add(AddonIssue('$p.categories', 'minimal 2 kategori'));
        for (int i = 0; i < c.length; i++) {
          if (_s(c[i]['name']).isEmpty) out.add(AddonIssue('$p.categories[$i].name', 'wajib diisi'));
          if (_len(c[i]['items']) == 0) out.add(AddonIssue('$p.categories[$i].items', 'kategori belum berisi item'));
        }
      },
    ),
    AddonModuleType(
      id: 'true_false',
      label: 'Benar–salah kilat',
      description: 'Pernyataan + "answer": true/false, opsional pembahasan. seconds_per_item = waktu per kartu.',
      template: {
        'type': 'true_false',
        'id': 'benar_salah_ipa',
        'title': 'Benar–Salah Kilat IPA',
        'difficulty': 'mudah',
        'seconds_per_item': 8,
        'statements': [
          {'text': 'Matahari adalah sebuah bintang.', 'answer': true},
          {'text': 'Bulan memancarkan cahayanya sendiri.', 'answer': false, 'explanation': 'Bulan memantulkan cahaya Matahari.'},
          {'text': 'Air mendidih pada 100 °C di permukaan laut.', 'answer': true},
          {'text': 'Paus termasuk ikan.', 'answer': false, 'explanation': 'Paus adalah mamalia — bernapas dengan paru-paru dan menyusui.'},
        ],
      },
      summary: (m) => '${_len(m['statements'])} pernyataan',
      check: (m, p, out) {
        final List<Map<String, dynamic>> l = _maps(m['statements']);
        if (l.isEmpty) out.add(AddonIssue('$p.statements', 'wajib berisi daftar pernyataan'));
        for (int i = 0; i < l.length; i++) {
          if (_s(l[i]['text']).isEmpty) out.add(AddonIssue('$p.statements[$i].text', 'wajib diisi'));
          if (l[i]['answer'] is! bool) out.add(AddonIssue('$p.statements[$i].answer', 'isi true (benar) atau false (salah)'));
        }
      },
    ),
    AddonModuleType(
      id: 'memory',
      label: 'Kartu memori',
      description: 'Pasangan kartu a ↔ b (istilah ↔ arti, gambar ↔ nama). Maksimal 12 pasangan per game.',
      template: {
        'type': 'memory',
        'id': 'memori_rumus_luas',
        'title': 'Kartu Memori: Rumus Luas',
        'difficulty': 'sedang',
        'pairs': [
          {'a': 'Luas persegi', 'b': 's × s'},
          {'a': 'Luas persegi panjang', 'b': 'p × l'},
          {'a': 'Luas segitiga', 'b': '½ × a × t'},
          {'a': 'Luas lingkaran', 'b': 'π × r²'},
        ],
      },
      summary: (m) => '${_len(m['pairs'])} pasangan',
      check: (m, p, out) {
        _pairs(m, p, out, 'a', 'b', min: 2);
        if (_len(m['pairs']) > 12) out.add(AddonIssue('$p.pairs', 'hanya 12 pasangan pertama yang dipakai (24 kartu)', error: false));
      },
    ),
    AddonModuleType(
      id: 'odd_one_out',
      label: 'Cari yang beda',
      description: 'Setiap ronde: minimal 3 item, "answer" = indeks item yang berbeda (mulai 0).',
      template: {
        'type': 'odd_one_out',
        'id': 'cari_yang_beda',
        'title': 'Cari yang Beda',
        'difficulty': 'mudah',
        'rounds': [
          {'items': ['Merkurius', 'Venus', 'Bulan', 'Mars'], 'answer': 2, 'explanation': 'Bulan adalah satelit, bukan planet.'},
          {'items': ['Segitiga', 'Persegi', 'Kubus', 'Lingkaran'], 'answer': 2, 'explanation': 'Kubus bangun ruang, lainnya bangun datar.'},
          {'items': ['🐬', '🐳', '🦈', '🦭'], 'answer': 2, 'explanation': 'Hiu adalah ikan; lainnya mamalia laut.'},
          {'items': ['Borobudur', 'Prambanan', 'Mendut', 'Monas'], 'answer': 3, 'explanation': 'Monas adalah monumen modern, bukan candi.'},
        ],
      },
      summary: (m) => '${_len(m['rounds'])} ronde',
      check: (m, p, out) {
        final List<Map<String, dynamic>> l = _maps(m['rounds']);
        if (l.isEmpty) out.add(AddonIssue('$p.rounds', 'wajib berisi daftar ronde'));
        for (int i = 0; i < l.length; i++) {
          final int n = _len(l[i]['items']);
          if (n < 3) out.add(AddonIssue('$p.rounds[$i].items', 'minimal 3 item'));
          final dynamic a = l[i]['answer'];
          if (a is! int || a < 0 || a >= n) out.add(AddonIssue('$p.rounds[$i].answer', 'harus angka 0–${n - 1} (indeks item yang berbeda)'));
        }
      },
    ),
    AddonModuleType(
      id: 'label_image',
      label: 'Labeli gambar',
      description: 'Gambar + label dengan posisi x,y relatif (0–1, dari kiri-atas). Unggah gambar di tab Aset. aspect (lebar/tinggi) opsional.',
      template: {
        'type': 'label_image',
        'id': 'labeli_bunga',
        'title': 'Labeli Bagian Bunga',
        'difficulty': 'sedang',
        'image': 'assets/bunga.png',
        'prompt': 'Pilih label lalu ketuk titik yang sesuai',
        'labels': [
          {'text': 'Mahkota', 'x': 0.5, 'y': 0.18},
          {'text': 'Benang sari', 'x': 0.62, 'y': 0.32},
          {'text': 'Putik', 'x': 0.5, 'y': 0.3},
          {'text': 'Kelopak', 'x': 0.32, 'y': 0.45},
        ],
      },
      summary: (m) => '${_len(m['labels'])} label',
      check: (m, p, out) {
        if (_s(m['image']).isEmpty) out.add(AddonIssue('$p.image', 'wajib diisi, mis. "assets/bunga.png" (unggah di tab Aset)'));
        final List<Map<String, dynamic>> l = _maps(m['labels']);
        if (l.length < 2) out.add(AddonIssue('$p.labels', 'minimal 2 label'));
        for (int i = 0; i < l.length; i++) {
          if (_s(l[i]['text']).isEmpty) out.add(AddonIssue('$p.labels[$i].text', 'wajib diisi'));
          for (final String k in ['x', 'y']) {
            final dynamic v = l[i][k];
            if (v is! num || v < 0 || v > 1) out.add(AddonIssue('$p.labels[$i].$k', 'angka 0–1 (posisi relatif terhadap lebar/tinggi gambar)'));
          }
        }
      },
    ),
    AddonModuleType(
      id: 'catch_answer',
      label: 'Tangkap jawaban',
      description: 'Arcade: jawaban berjatuhan. Per ronde: prompt, correct[], wrong[]. target = jumlah tangkapan per ronde, lives = nyawa.',
      template: {
        'type': 'catch_answer',
        'id': 'tangkap_jawaban',
        'title': 'Tangkap Jawaban',
        'difficulty': 'sedang',
        'lives': 3,
        'target': 5,
        'seconds_per_round': 25,
        'rounds': [
          {'prompt': 'Tangkap BILANGAN PRIMA!', 'correct': ['2', '3', '5', '7', '11'], 'wrong': ['4', '6', '8', '9', '10']},
          {
            'prompt': 'Tangkap KATA BENDA!',
            'correct': ['meja', 'buku', 'kucing', 'sekolah', 'sepeda'],
            'wrong': ['berlari', 'indah', 'cepat', 'makan', 'tidur'],
          },
          {'prompt': 'Tangkap hewan MAMALIA!', 'correct': ['🐄', '🐬', '🐘', '🦇', '🐒'], 'wrong': ['🐍', '🐸', '🐟', '🦅', '🐢']},
        ],
      },
      summary: (m) => '${_len(m['rounds'])} ronde',
      check: (m, p, out) {
        final List<Map<String, dynamic>> l = _maps(m['rounds']);
        if (l.isEmpty) out.add(AddonIssue('$p.rounds', 'wajib berisi daftar ronde'));
        for (int i = 0; i < l.length; i++) {
          if (_len(l[i]['correct']) == 0) out.add(AddonIssue('$p.rounds[$i].correct', 'isi jawaban yang harus ditangkap'));
          if (_len(l[i]['wrong']) == 0) out.add(AddonIssue('$p.rounds[$i].wrong', 'sebaiknya ada jawaban pengecoh', error: false));
        }
      },
    ),
    AddonModuleType(
      id: 'math_race',
      label: 'Hitung kilat',
      description: 'Soal hitung otomatis lewat "generator" (ops: + − × ÷, min, max, count) atau daftar "questions" [{q, answer}]. time_limit = detik.',
      template: {
        'type': 'math_race',
        'id': 'hitung_kilat_perkalian',
        'title': 'Hitung Kilat Perkalian',
        'difficulty': 'sedang',
        'time_limit': 60,
        'generator': {'ops': ['×'], 'min': 2, 'max': 10, 'count': 25},
      },
      summary: (m) => _len(m['questions']) > 0 ? '${_len(m['questions'])} soal' : '${((m['generator'] as Map?)?['count']) ?? 20} soal otomatis',
      check: (m, p, out) {
        final List<Map<String, dynamic>> q = _maps(m['questions']);
        if (q.isNotEmpty) {
          for (int i = 0; i < q.length; i++) {
            if (_s(q[i]['q']).isEmpty || _s(q[i]['answer']).isEmpty) out.add(AddonIssue('$p.questions[$i]', 'isi "q" dan "answer" (angka)'));
          }
        } else {
          final Map<String, dynamic> g = (m['generator'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
          for (final String o in _strs(g['ops'])) {
            if (!const {'+', '-', '−', '×', 'x', '*', '÷', '/'}.contains(o)) out.add(AddonIssue('$p.generator.ops', 'operasi "$o" tidak dikenal (+ − × ÷)'));
          }
          if (_int(g['max'], 20) <= _int(g['min'], 1)) out.add(AddonIssue('$p.generator', '"max" harus lebih besar dari "min"'));
        }
      },
    ),
    AddonModuleType(
      id: 'picture_reveal',
      label: 'Tebak gambar',
      description: 'Gambar tertutup kotak; setiap soal benar membuka kotak. Isi image, answer, accept[] (jawaban lain), options[] (opsional pilihan), questions[].',
      template: {
        'type': 'picture_reveal',
        'id': 'tebak_gambar_candi',
        'title': 'Tebak Gambar: Warisan Budaya',
        'difficulty': 'sedang',
        'image': 'assets/borobudur.jpg',
        'answer': 'Candi Borobudur',
        'accept': ['Borobudur'],
        'prompt': 'Bangunan apakah ini?',
        'options': ['Candi Borobudur', 'Candi Prambanan', 'Monas', 'Candi Mendut'],
        'questions': [
          {'q': 'Candi Borobudur terletak di provinsi …', 'options': ['Jawa Tengah', 'Jawa Timur', 'DIY', 'Bali'], 'answer': 0},
          {'q': 'Borobudur dibangun pada masa Dinasti …', 'options': ['Syailendra', 'Sanjaya', 'Rajasa', 'Isyana'], 'answer': 0},
          {'q': 'Borobudur merupakan candi agama …', 'options': ['Hindu', 'Buddha', 'Islam', 'Kristen'], 'answer': 1},
          {'q': 'Relief Borobudur dibaca searah …', 'options': ['Jarum jam (pradaksina)', 'Berlawanan jarum jam', 'Dari atas', 'Acak'], 'answer': 0},
        ],
      },
      summary: (m) => '${_len(m['questions'])} soal',
      check: (m, p, out) {
        if (_s(m['image']).isEmpty) out.add(AddonIssue('$p.image', 'wajib diisi (unggah di tab Aset)'));
        if (_s(m['answer']).isEmpty) out.add(AddonIssue('$p.answer', 'wajib diisi'));
        final List<String> o = _strs(m['options']);
        if (o.isNotEmpty && !o.contains(_s(m['answer']))) out.add(AddonIssue('$p.options', 'pilihan harus memuat jawaban "${_s(m['answer'])}"'));
        _questions(m, p, out, min: 1);
      },
    ),
    AddonModuleType(
      id: 'spin_wheel',
      label: 'Roda soal',
      description: 'Putar roda berisi nilai (segments) lalu jawab soal. spins = jumlah putaran.',
      template: {
        'type': 'spin_wheel',
        'id': 'roda_soal_matematika',
        'title': 'Roda Soal Matematika',
        'difficulty': 'sedang',
        'spins': 6,
        'segments': [10, 20, 50, 10, 30, 100, 20, 40],
        'questions': [
          {'q': '12 × 8 = …', 'options': ['96', '86', '108', '92'], 'answer': 0},
          {'q': 'Akar kuadrat dari 144 adalah …', 'options': ['12', '14', '11', '16'], 'answer': 0},
          {'q': '25% dari 80 = …', 'options': ['20', '25', '16', '40'], 'answer': 0},
          {'q': 'Hasil 3² + 4² = …', 'options': ['25', '49', '14', '7'], 'answer': 0},
        ],
      },
      summary: (m) => '${_len(m['questions'])} soal',
      check: (m, p, out) {
        _questions(m, p, out, min: 1);
        for (final String s in _strs(m['segments'])) {
          if (int.tryParse(s) == null) out.add(AddonIssue('$p.segments', 'nilai roda harus angka ("$s")'));
        }
      },
    ),
    AddonModuleType(
      id: 'quiz',
      label: 'Kuis kilat',
      description: 'Soal pilihan ganda: "answer" = indeks opsi benar (mulai 0). seconds_per_question opsional.',
      template: {
        'type': 'quiz',
        'id': 'kuis_kilat_tata_surya',
        'title': 'Kuis Kilat Tata Surya',
        'difficulty': 'mudah',
        'seconds_per_question': 20,
        'shuffle': true,
        'questions': [
          {
            'q': 'Planet terbesar di tata surya adalah …',
            'options': ['Mars', 'Jupiter', 'Bumi', 'Venus'],
            'answer': 1,
            'explanation': 'Diameter Jupiter ±11 kali Bumi.',
          },
          {'q': 'Planet yang dijuluki planet merah adalah …', 'options': ['Mars', 'Merkurius', 'Saturnus', 'Uranus'], 'answer': 0},
          {'q': 'Satelit alami Bumi adalah …', 'options': ['Titan', 'Bulan', 'Europa', 'Phobos'], 'answer': 1},
          {'q': 'Lapisan atmosfer tempat terjadinya cuaca …', 'options': ['Troposfer', 'Stratosfer', 'Mesosfer', 'Termosfer'], 'answer': 0},
        ],
      },
      summary: (m) => '${_len(m['questions'])} soal',
      check: (m, p, out) {
        _questions(m, p, out, min: 1);
      },
    ),
    AddonModuleType(
      id: 'snakes_ladders',
      label: 'Ular tangga edukasi',
      description: 'Papan 30/50/100 kotak, 1–4 pemain. Di kaki tangga & kepala ular siswa menjawab soal. ladders/snakes [[dari, ke], ...] opsional (otomatis bila kosong).',
      template: {
        'type': 'snakes_ladders',
        'id': 'ular_tangga_ipa',
        'title': 'Ular Tangga IPA',
        'difficulty': 'mudah',
        'board_size': 50,
        'players': ['Tim Merah', 'Tim Biru'],
        'instructions': 'Bergantian melempar dadu. Di kaki tangga jawab benar untuk naik; di kepala ular jawab benar agar tidak turun. Dadu 6 = lempar lagi.',
        'questions': [
          {'q': 'Hewan yang bernapas dengan insang …', 'options': ['Ikan', 'Kucing', 'Burung', 'Katak dewasa'], 'answer': 0},
          {'q': 'Perubahan wujud cair → gas disebut …', 'options': ['Menguap', 'Membeku', 'Mencair', 'Mengembun'], 'answer': 0},
          {'q': 'Alat pernapasan manusia …', 'options': ['Paru-paru', 'Jantung', 'Ginjal', 'Hati'], 'answer': 0},
          {'q': 'Sumber energi utama di Bumi …', 'options': ['Matahari', 'Bulan', 'Angin', 'Batu bara'], 'answer': 0},
        ],
      },
      summary: (m) => '${_len(m['questions'])} soal · ${m['board_size'] ?? 50} kotak',
      check: (m, p, out) {
        _questions(m, p, out, min: 1);
        if (_len(m['questions']) < 6) out.add(AddonIssue('$p.questions', 'sebaiknya minimal 6 soal agar tidak cepat berulang', error: false));
        final int size = _int(m['board_size'], 50);
        if (!const [30, 50, 100].contains(size)) out.add(AddonIssue('$p.board_size', 'pilih 30, 50, atau 100'));
        if (_len(m['players']) > 4) out.add(AddonIssue('$p.players', 'maksimal 4 pemain', error: false));
        for (final String k in ['ladders', 'snakes']) {
          final dynamic l = m[k];
          if (l == null) continue;
          if (l is! List) {
            out.add(AddonIssue('$p.$k', 'format [[dari, ke], ...]'));
            continue;
          }
          for (int i = 0; i < l.length; i++) {
            final dynamic e = l[i];
            final bool ok = e is List && e.length == 2 && e[0] is int && e[1] is int && (k == 'ladders' ? e[1] > e[0] : e[1] < e[0]) && e[0] > 1 && e[0] < size;
            if (!ok) out.add(AddonIssue('$p.$k[$i]', k == 'ladders' ? 'tangga: [kaki, puncak] dengan puncak > kaki' : 'ular: [kepala, ekor] dengan ekor < kepala'));
          }
        }
      },
    ),
    AddonModuleType(
      id: 'quiz_ladder',
      label: 'Tangga juara',
      description: 'Soal berurutan dari mudah ke sulit (seperti kuis jutaan). levels = jumlah anak tangga; soal lebih = cadangan "Ganti soal". safe_levels = titik aman.',
      template: {
        'type': 'quiz_ladder',
        'id': 'tangga_juara_pengetahuan',
        'title': 'Tangga Juara Pengetahuan Umum',
        'difficulty': 'sulit',
        'levels': 5,
        'safe_levels': [5],
        'seconds_per_question': 30,
        'instructions': 'Soal makin sulit. Anak tangga 5 adalah titik aman. Bantuan 50:50 & Ganti soal masing-masing sekali.',
        'questions': [
          {'q': 'Ibu kota Indonesia saat ini (2024) secara hukum …', 'options': ['Jakarta', 'Nusantara', 'Bandung', 'Surabaya'], 'answer': 1},
          {'q': 'Lambang negara Indonesia …', 'options': ['Garuda Pancasila', 'Harimau', 'Komodo', 'Elang Jawa'], 'answer': 0},
          {
            'q': 'Lagu kebangsaan Indonesia diciptakan oleh …',
            'options': ['W.R. Supratman', 'Ismail Marzuki', 'C. Simanjuntak', 'Kusbini'],
            'answer': 0,
          },
          {'q': 'Hari Sumpah Pemuda diperingati setiap …', 'options': ['28 Oktober', '17 Agustus', '2 Mei', '10 November'], 'answer': 0},
          {'q': 'Gunung tertinggi di Indonesia …', 'options': ['Puncak Jaya', 'Semeru', 'Rinjani', 'Kerinci'], 'answer': 0},
        ],
      },
      summary: (m) => '${_len(m['questions'])} soal',
      check: (m, p, out) {
        _questions(m, p, out, min: 3);
        final int lv = _int(m['levels'], 10);
        if (_len(m['questions']) < lv) out.add(AddonIssue('$p.levels', 'soal (${_len(m['questions'])}) kurang dari jumlah anak tangga ($lv) — tangga dipendekkan', error: false));
      },
    ),
    AddonModuleType(
      id: 'adventure',
      label: 'Petualangan per level',
      description: 'Peta level bertahap. Level: story (dialog), challenge {game, ref: id materi lain} atau tulis langsung, pass_stars, reward, outro, choices (cabang), next. map + pos [x,y] opsional.',
      template: {
        'type': 'adventure',
        'id': 'petualangan_1',
        'title': 'Petualangan Pertama',
        'lives': 3,
        'hero': {'name': 'Raka', 'avatar': '🧒'},
        'levels': [
          {
            'id': 'l1',
            'title': 'Gerbang Desa',
            'icon': '🏡',
            'story': [{'who': 'Kakek', 'text': 'Selamat datang, Raka! Jawab teka-teki ini untuk membuka gerbang.', 'avatar': '👴'}],
            'challenge': {'game': 'quiz', 'questions': [{'q': '2 + 3 × 4 = …', 'options': ['14', '20', '24', '11'], 'answer': 0}]},
            'reward': {'item': 'Kunci Gerbang', 'icon': '🗝️'},
          },
          {
            'id': 'l2',
            'title': 'Persimpangan',
            'icon': '🧭',
            'story': [{'who': 'Raka', 'text': 'Ada dua jalan…'}],
            'choices': [{'text': 'Lewat sungai', 'goto': 'l3'}, {'text': 'Lewat bukit', 'goto': 'l3'}],
          },
          {
            'id': 'l3',
            'title': 'Gua Rahasia',
            'icon': '🕳️',
            'challenge': {'game': 'matching', 'ref': 'id_materi_pasangkan'},
            'pass_stars': 2,
            'reward': {'item': 'Peta Harta', 'icon': '🗺️'},
            'outro': [{'who': 'Kakek', 'text': 'Hebat! Petualanganmu selesai.', 'avatar': '👴'}],
          },
        ],
      },
      summary: (m) => '${_len(m['levels'])} level',
      check: (m, p, out) {
        _adventure(m, p, out);
      },
    ),
  ];
}
