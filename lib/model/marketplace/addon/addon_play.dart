// ============================================================================
// ENGINE "play" (PINTU TUNGGAL) — JENIS MATERI UNTUK SUPERADMIN
// ----------------------------------------------------------------------------
// Di superadmin, satu addon "play" disusun dari beberapa materi biasa:
//   • play_game     satu permainan (template + sumber data + aturan)
//   • play_content  bank konten: words, questions, pairs, … (boleh banyak,
//                   mis. satu per level; "lazy": true → gambarnya diunduh
//                   saat game dibuka, bukan saat Pasang)
//   • play_skin     warna aksen, sampul, latar, musik (cukup satu)
// Skulhub menggabungkan semuanya saat membaca paket (play_format.dart).
// Daftar template di bawah harus sama dengan PlayFormat di Skulhub.
// ============================================================================

import 'addon_engines.dart';
import 'addon_pack.dart';

class AddonPlayTemplate {
  final String id, label, group, bank, blurb;
  final int minItems;
  final bool ready; // false = sudah boleh ditulis, tampil "segera hadir" di Skulhub
  const AddonPlayTemplate(this.id, this.label, this.group, this.bank, this.blurb, {this.minItems = 1, this.ready = true});
}

class AddonPlay {
  static const List<String> banks = ['words', 'questions', 'pairs', 'sentences', 'statements', 'categories', 'sequences', 'odd_one_out', 'catch'];

  static const List<AddonPlayTemplate> templates = [
    // kosakata bergambar
    AddonPlayTemplate('vocab_set', 'Paket Kosakata', 'Kosakata', 'words', 'Kartu, kuis dengar, kuis gambar, eja & game sekaligus', minItems: 4),
    AddonPlayTemplate('cards', 'Kartu Kata', 'Kosakata', 'words', 'Kartu bolak-balik bergambar'),
    AddonPlayTemplate('listen_quiz', 'Kuis Dengar', 'Kosakata', 'words', 'Dengar kata, pilih gambar', minItems: 4),
    AddonPlayTemplate('picture_quiz', 'Kuis Gambar', 'Kosakata', 'words', 'Lihat gambar, pilih kata', minItems: 4),
    AddonPlayTemplate('spell', 'Eja Kata', 'Kosakata', 'words', 'Ketik kata dari gambar'),
    AddonPlayTemplate('falling_pictures', 'Hujan Gambar', 'Kosakata', 'words', 'Ketuk gambar yang jatuh sesuai kata', minItems: 4),
    AddonPlayTemplate('guess_picture', 'Tebak Gambar', 'Kosakata', 'words', 'Gambar terbuka perlahan', minItems: 4),
    AddonPlayTemplate('memory_match', 'Pasangkan Gambar', 'Kosakata', 'words', 'Pasangkan gambar & kata', minItems: 4),
    // kata
    AddonPlayTemplate('crossword', 'TTS Interaktif', 'Kata', 'words', 'Teka-teki silang', minItems: 3),
    AddonPlayTemplate('word_search', 'Cari Kata', 'Kata', 'words', 'Temukan kata di kotak huruf', minItems: 3),
    AddonPlayTemplate('scramble', 'Susun Huruf', 'Kata', 'words', 'Susun huruf acak'),
    AddonPlayTemplate('guess_word', 'Tebak Kata', 'Kata', 'words', 'Tebak huruf sebelum balon pecah'),
    AddonPlayTemplate('fill_blank', 'Isi Rumpang', 'Kata', 'sentences', 'Lengkapi kalimat [ ]'),
    // konsep
    AddonPlayTemplate('matching', 'Pasangkan', 'Konsep', 'pairs', 'Pasangkan kiri–kanan', minItems: 2),
    AddonPlayTemplate('memory', 'Kartu Memori', 'Konsep', 'pairs', 'Balik dua kartu yang cocok', minItems: 2),
    AddonPlayTemplate('sequence', 'Urutkan', 'Konsep', 'sequences', 'Seret ke urutan benar'),
    AddonPlayTemplate('categorize', 'Kelompokkan', 'Konsep', 'categories', 'Masukkan ke kelompok', minItems: 2),
    AddonPlayTemplate('true_false', 'Benar–Salah Kilat', 'Konsep', 'statements', 'Geser benar / salah'),
    AddonPlayTemplate('odd_one_out', 'Cari yang Beda', 'Konsep', 'odd_one_out', 'Temukan yang bukan kelompoknya'),
    AddonPlayTemplate('label_image', 'Labeli Gambar', 'Konsep', '', 'Isi langsung "image" & "labels"'),
    // arcade ringan
    AddonPlayTemplate('catch_answer', 'Tangkap Jawaban', 'Arcade', 'catch', 'Ketuk jawaban benar yang jatuh'),
    AddonPlayTemplate('math_race', 'Hitung Kilat', 'Arcade', '', 'Hitungan cepat (pakai "rules")'),
    AddonPlayTemplate('picture_reveal', 'Buka Gambar', 'Arcade', 'questions', 'Jawab soal untuk membuka gambar'),
    AddonPlayTemplate('spin_wheel', 'Roda Soal', 'Arcade', 'questions', 'Putar roda, jawab soal'),
    // papan & kuis
    AddonPlayTemplate('quiz', 'Kuis Kilat', 'Papan & Kuis', 'questions', 'Pilihan ganda beruntun'),
    AddonPlayTemplate('snakes_ladders', 'Ular Tangga', 'Papan & Kuis', 'questions', 'Ular tangga bersoal'),
    AddonPlayTemplate('quiz_ladder', 'Tangga Juara', 'Papan & Kuis', 'questions', 'Soal makin sulit'),
    AddonPlayTemplate('adventure', 'Petualangan', 'Petualangan', '', 'Isi langsung "levels" (tantangan "ref" = id game)'),
    // arcade Flame
    AddonPlayTemplate('runner', 'Lari & Jawab', 'Arcade Flame', 'questions', 'Geser ke jalur jawaban benar'),
    AddonPlayTemplate('shooter', 'Tembak Jawaban', 'Arcade Flame', 'questions', 'Ketuk jawaban benar yang jatuh'),
    AddonPlayTemplate('catcher', 'Keranjang Jawaban', 'Arcade Flame', 'catch', 'Geser keranjang, tangkap yang sesuai'),
    AddonPlayTemplate('maze', 'Labirin Soal', 'Arcade Flame', 'questions', 'Jalan ke pintu jawaban benar'),
    AddonPlayTemplate('balloon_pop', 'Letus Balon', 'Arcade Flame', 'words', 'Letuskan balon yang cocok', minItems: 4),
    // arcade 3D (flutter_scene) — perangkat tanpa dukungan 3D otomatis memakai versi 2D
    AddonPlayTemplate('runner3d', 'Lari 3D', 'Arcade 3D', 'questions', 'Lari di 3 jalur 3D, lewati gerbang jawaban benar. Opsional "models": {"player": "assets/…glb"}, "model_scale"'),
    AddonPlayTemplate('explorer3d', 'Jelajah 3D', 'Arcade 3D', 'words', 'Jelajah area bertema (hutan/senja/salju/museum atau kit Pustaka Dunia 3D): "rooms" [{title, world|kit, source "words:tag", enemies 0–3, enemy, chests 0|1}], "mode" pameran|misi, "chest_source", "character", "pets"', minItems: 3),
    AddonPlayTemplate('platformer', 'Petualang Lompat', 'Petualangan', 'questions', 'Lari & lompat, sundul blok soal "?" — level dari "map" / "tiled" / "length"'),
  ];

  static const Map<String, String> aliases = {'quiz_set': 'quiz', 'tts': 'crossword', 'flashcards': 'cards', 'vocab_theme': 'vocab_set'};

  static AddonPlayTemplate? template(String? id) {
    final String k = aliases[id] ?? '${id ?? ''}';
    for (final AddonPlayTemplate t in templates) {
      if (t.id == k) return t;
    }
    return null;
  }

  /// Bank yang bisa dibuat otomatis dari bank lain (sama dengan Skulhub).
  static const Map<String, List<String>> derivable = {
    'questions': ['words', 'pairs'],
    'pairs': ['words'],
    'statements': ['words', 'questions'],
    'sentences': ['words'],
    'categories': ['words'],
    'catch': ['categories', 'words'],
  };

  static String _s(dynamic v) => '${v ?? ''}'.trim();
  static List<String> _strs(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (x != null && '$x'.trim().isNotEmpty) '$x'.trim()];
  static List<Map<String, dynamic>> _maps(dynamic v) => [for (final dynamic x in (v is List ? v : const [])) if (x is Map) x.cast<String, dynamic>()];
  static List<String> _tags(Map<String, dynamic> m) {
    final dynamic t = m['tags'] ?? m['tag'];
    return t is List ? _strs(t) : (_s(t).isEmpty ? const [] : [_s(t)]);
  }

  /// "words:buah,sayur" / { "bank": "words", "tags": [...] } → (bank, tags)
  static (String, List<String>) parseSource(dynamic source, String fallback) {
    if (source is String && source.trim().isNotEmpty) {
      final List<String> p = source.split(':');
      return (p.first.trim(), p.length > 1 ? p[1].split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() : const []);
    }
    if (source is Map) return (_s(source['bank']).isEmpty ? fallback : _s(source['bank']), _strs(source['tags'] is List ? source['tags'] : [source['tag']]));
    return (fallback, const []);
  }

  // ------------------------------------------------------------------ jenis materi
  static final AddonModuleType game = AddonModuleType(
    id: 'play_game',
    label: 'Game',
    description: 'Satu permainan. "template": ${templates.where((t) => t.ready).map((t) => t.id).join(', ')}. '
        '"source" mengambil isi dari bank konten, mis. "words:buah". Opsional: "rules", "group" (judul level), "requires" (id game sebelumnya), "cover", "sprites".',
    template: {
      'type': 'play_game',
      'id': 'hujan_buah',
      'title': 'Hujan Buah',
      'template': 'falling_pictures',
      'source': 'words:buah',
      'rules': {'speed': 2},
      'group': 'Level 1',
    },
    summary: (m) => template('${m['template']}')?.label ?? '${m['template'] ?? '-'}',
    check: (m, p, out) {
      final String tid = _s(m['template']);
      if (tid.isEmpty) {
        out.add(AddonIssue('$p.template', 'pilih template, mis. "quiz", "falling_pictures", "runner"'));
        return;
      }
      final AddonPlayTemplate? t = template(tid);
      if (t == null) {
        out.add(AddonIssue('$p.template', 'template "$tid" tidak dikenal. Pilihan: ${templates.map((x) => x.id).join(', ')}'));
        return;
      }
      if (!t.ready) out.add(AddonIssue('$p.template', '"${t.label}" segera hadir — untuk sementara tampil "Segera" di Skulhub', error: false));
      final (String bank, _) = parseSource(m['source'], t.bank);
      if (m['source'] != null && !banks.contains(bank)) out.add(AddonIssue('$p.source', 'bank "$bank" tidak dikenal (${banks.join(', ')})'));
      if (t.id == 'adventure' && _maps(m['levels'] ?? (m['data'] is Map ? (m['data'] as Map)['levels'] : null)).isEmpty) out.add(AddonIssue('$p.levels', 'petualangan butuh daftar "levels"'));
      if (t.id == 'label_image' && (_s(m['image']).isEmpty || _maps(m['labels']).isEmpty)) out.add(AddonIssue(p, 'Labeli Gambar butuh "image" dan "labels"'));
      final dynamic rules = m['rules'];
      if (rules != null && rules is! Map) out.add(AddonIssue('$p.rules', 'harus berupa objek { }'));
      if (rules is Map) {
        final dynamic sp = rules['speed'];
        if (sp != null && (sp is! num || sp < 1 || sp > 3)) out.add(AddonIssue('$p.rules.speed', 'isi angka 1 (pelan) – 3 (cepat)', error: false));
        final String mode = _s(rules['mode']);
        if (t.id == 'balloon_pop' && mode.isNotEmpty && !const {'read', 'listen', 'picture'}.contains(mode)) out.add(AddonIssue('$p.rules.mode', 'pilih "read", "listen", atau "picture"', error: false));
      }
      final dynamic sprites = m['sprites'];
      if (sprites != null && sprites is! Map) out.add(AddonIssue('$p.sprites', 'harus berupa objek { "player": "assets/…" }'));
      final dynamic models = m['models'];
      if (models != null && models is! Map) out.add(AddonIssue('$p.models', 'harus berupa objek { "player": "assets/…glb" }'));
      if (models is Map) {
        for (final MapEntry<dynamic, dynamic> e in models.entries) {
          if (!'${e.value}'.toLowerCase().endsWith('.glb')) out.add(AddonIssue('$p.models.${e.key}', 'isi path file .glb (glTF biner)', error: false));
        }
      }
      if (t.id == 'platformer') _checkPlatformer(m, p, out);
      if (t.id == 'explorer3d') _checkExplorer(m, p, out);
      if (t.id.endsWith('3d')) _checkLibraryRefs(m, p, out);
    },
  );

  static final RegExp _libId = RegExp(r'^[a-z0-9_]{3,40}$');

  /// "character", "kit", "pets" → id dari Pustaka Karakter 3D / Pustaka Dunia 3D.
  static void _checkLibraryRefs(Map<String, dynamic> m, String p, List<AddonIssue> out) {
    final Map<String, dynamic> d = m['data'] is Map ? (m['data'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    final String c = _s(m['character'] ?? d['character']);
    if (c.isNotEmpty && !_libId.hasMatch(c)) out.add(AddonIssue('$p.character', 'id karakter dari Pustaka Karakter 3D, mis. "bunny"', error: false));
    final String k = _s(m['kit'] ?? d['kit']);
    if (k.isNotEmpty && !_libId.hasMatch(k)) out.add(AddonIssue('$p.kit', 'id kit dari Pustaka Dunia 3D, mis. "hutan_pagi"', error: false));
    final dynamic pets = m['pets'] ?? d['pets'];
    if (pets != null && (pets is! List || pets.any((x) => !_libId.hasMatch('$x')))) out.add(AddonIssue('$p.pets', 'daftar id karakter, mis. ["cat", "dog"]', error: false));
  }

  /// Jelajah 3D: area, tema, jumlah penjaga, dan mode pameran/misi.
  static void _checkExplorer(Map<String, dynamic> m, String p, List<AddonIssue> out) {
    final Map<String, dynamic> d = m['data'] is Map ? (m['data'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
    const Set<String> worlds = {'hutan', 'senja', 'salju', 'museum', 'kota', 'pantai', 'taman', 'sekolah'};
    final String mode = _s(m['mode'] ?? d['mode']);
    if (mode.isNotEmpty && mode != 'pameran' && mode != 'misi') out.add(AddonIssue('$p.mode', 'pilih "pameran" atau "misi"', error: false));
    final dynamic raw = m['rooms'] ?? d['rooms'];
    if (raw != null && raw is! List) out.add(AddonIssue('$p.rooms', 'harus berupa daftar area [ { "title", "world", "source" } ]'));
    final List<Map<String, dynamic>> rooms = _maps(raw);
    if (rooms.length > 6) out.add(AddonIssue('$p.rooms', 'maksimal 6 area', error: false));
    for (int i = 0; i < rooms.length; i++) {
      final Map<String, dynamic> r = rooms[i];
      final String w = _s(r['world']);
      if (w.isNotEmpty && !worlds.contains(w) && !RegExp(r'^[a-z0-9_]{3,40}$').hasMatch(w)) out.add(AddonIssue('$p.rooms[$i].world', 'tema: ${worlds.join(', ')}, atau id kit dari Pustaka Dunia 3D', error: false));
      if (r['source'] == null && r['items'] is! List) out.add(AddonIssue('$p.rooms[$i]', 'isi "source" (mis. "words:jelajah_tumbuhan") atau "items"'));
      final (String bank, _) = parseSource(r['source'], 'words');
      if (r['source'] != null && bank != 'words') out.add(AddonIssue('$p.rooms[$i].source', 'benda diambil dari bank "words"'));
      final dynamic e = r['enemies'];
      if (e != null && (e is! num || e < 0 || e > 3)) out.add(AddonIssue('$p.rooms[$i].enemies', 'isi 0 sampai 3', error: false));
      final String en = _s(r['enemy']);
      if (en.isNotEmpty && !_libId.hasMatch(en)) out.add(AddonIssue('$p.rooms[$i].enemy', 'jamur, kumbang, bola, robot, kepiting, atau id monster dari Pustaka Karakter 3D', error: false));
      final String kt = _s(r['kit']);
      if (kt.isNotEmpty && !_libId.hasMatch(kt)) out.add(AddonIssue('$p.rooms[$i].kit', 'id kit dari Pustaka Dunia 3D', error: false));
    }
  }

  /// Peta platformer: "map" (teks), "tiled" (assets/…tmj), atau "length" (otomatis).
  static void _checkPlatformer(Map<String, dynamic> m, String p, List<AddonIssue> out) {
    final dynamic map = m['map'];
    final String tiled = _s(m['tiled']);
    if (map != null && tiled.isNotEmpty) out.add(AddonIssue(p, 'isi salah satu: "map" atau "tiled" (keduanya ada — "tiled" dipakai)', error: false));
    if (map != null && tiled.isEmpty) {
      final List<String> rows = map is List ? [for (final dynamic r in map) '$r'] : (map is String ? map.split('\n') : const <String>[]);
      if (rows.isEmpty) {
        out.add(AddonIssue('$p.map', 'peta teks berupa daftar baris, mis. ["......", "S..?.G", "######"]'));
        return;
      }
      int w = 0;
      for (final String r in rows) {
        if (r.length > w) w = r.length;
      }
      if (rows.length > 40 || w > 400) out.add(AddonIssue('$p.map', 'peta maksimal 400 kolom × 40 baris (sekarang $w × ${rows.length})'));
      final String all = rows.join();
      if (!all.contains('#') && !all.contains('B') && !all.contains('=')) out.add(AddonIssue('$p.map', 'peta belum punya pijakan (#, B, atau =)'));
      if (!all.contains('S')) out.add(AddonIssue('$p.map', 'tanpa "S" — pemain mulai di kolom kiri', error: false));
      if (!all.contains('G')) out.add(AddonIssue('$p.map', 'tanpa "G" — bendera finis di ujung kanan', error: false));
      if (!all.contains('?')) out.add(AddonIssue('$p.map', 'belum ada blok soal "?"', error: false));
      final String bad = all.replaceAll(RegExp(r'[#B=?o E^CSG.]'), '');
      if (bad.isNotEmpty) out.add(AddonIssue('$p.map', 'karakter tidak dikenal (dipakai: # B = ? o E ^ C S G . spasi)', error: false));
    }
    if (tiled.isNotEmpty) {
      if (!tiled.startsWith('assets/') || !(tiled.endsWith('.tmj') || tiled.endsWith('.json'))) out.add(AddonIssue('$p.tiled', 'isi path aset Tiled JSON, mis. "assets/level1.tmj"'));
      out.add(AddonIssue('$p.tiled', 'di Tiled: tileset "Embed in map", Tile Layer Format = CSV, peta tidak "Infinite"; cantumkan gambar tileset di "assets" game ini', error: false));
    }
    final dynamic len = m['length'];
    if (len != null && (len is! num || len < 40 || len > 400)) out.add(AddonIssue('$p.length', 'panjang level otomatis 40–400 ubin', error: false));
  }

  static final AddonModuleType content = AddonModuleType(
    id: 'play_content',
    label: 'Bank konten',
    description: 'Data yang dipakai bersama banyak game: ${banks.join(', ')}. Beri "tags" agar bisa dipilih per game. "lazy": true = gambarnya diunduh saat game dibuka.',
    template: {
      'type': 'play_content',
      'id': 'kata_buah_sayur',
      'title': 'Kata: buah & sayur',
      'words': [
        {'word': 'apple', 'meaning': 'apel', 'emoji': '🍎', 'tags': ['buah']},
        {'word': 'banana', 'meaning': 'pisang', 'emoji': '🍌', 'tags': ['buah']},
        {'word': 'orange', 'meaning': 'jeruk', 'emoji': '🍊', 'tags': ['buah']},
        {'word': 'grape', 'meaning': 'anggur', 'emoji': '🍇', 'tags': ['buah']},
        {'word': 'carrot', 'meaning': 'wortel', 'emoji': '🥕', 'tags': ['sayur']},
        {'word': 'corn', 'meaning': 'jagung', 'emoji': '🌽', 'tags': ['sayur']},
      ],
      'questions': [
        {'q': 'Which one is a fruit?', 'options': ['carrot', 'apple', 'corn'], 'answer': 'apple'},
      ],
    },
    summary: (m) => [for (final String b in banks) if (m[b] is List && (m[b] as List).isNotEmpty) '${(m[b] as List).length} $b'].join(' · '),
    check: (m, p, out) {
      bool any = false;
      for (final String b in banks) {
        final dynamic v = m[b];
        if (v == null) continue;
        if (v is! List) {
          out.add(AddonIssue('$p.$b', 'harus berupa daftar [ … ]'));
          continue;
        }
        if (v.isNotEmpty) any = true;
      }
      if (!any) out.add(AddonIssue(p, 'isi minimal satu bank: ${banks.join(', ')}'));
      final List<Map<String, dynamic>> words = _maps(m['words']);
      int noPic = 0;
      for (int i = 0; i < words.length; i++) {
        if (_s(words[i]['word']).isEmpty) out.add(AddonIssue('$p.words[$i].word', 'wajib diisi'));
        if (_s(words[i]['emoji']).isEmpty && _s(words[i]['image']).isEmpty) noPic++;
      }
      // satu catatan saja: kamus besar wajar punya kata abstrak tanpa gambar
      if (noPic > 0) out.add(AddonIssue('$p.words', '$noPic kata tanpa "emoji"/"image" — kata itu tidak ikut game gambar (kartu, eja, teka-teki tetap bisa)', error: false));
      final List<Map<String, dynamic>> qs = _maps(m['questions']);
      for (int i = 0; i < qs.length; i++) {
        final List<String> o = _strs(qs[i]['options']);
        if (_s(qs[i]['q']).isEmpty) out.add(AddonIssue('$p.questions[$i].q', 'pertanyaan wajib diisi'));
        if (o.length < 2) out.add(AddonIssue('$p.questions[$i].options', 'minimal 2 pilihan'));
        final dynamic a = qs[i]['answer'];
        if (o.length >= 2 && !(a is num ? a >= 0 && a < o.length : o.contains(_s(a)))) out.add(AddonIssue('$p.questions[$i].answer', 'isi indeks (mulai 0) atau teks pilihan yang benar'));
      }
    },
  );

  static final AddonModuleType skin = AddonModuleType(
    id: 'play_skin',
    label: 'Tampilan & musik',
    description: 'Warna aksen (hex), gambar sampul/latar hub, dan musik latar mp3 (diputar berulang, ada tombol bisu). Cukup satu per addon.',
    template: {'type': 'play_skin', 'id': 'tampilan', 'title': 'Tampilan', 'accent': '#F97316', 'cover': 'assets/cover.jpg', 'music': 'assets/musik.mp3'},
    summary: (m) => [if (_s(m['accent']).isNotEmpty) _s(m['accent']), if (_s(m['music']).isNotEmpty) 'musik'].join(' · '),
    check: (m, p, out) {
      final String a = _s(m['accent']).replaceFirst('#', '');
      if (a.isNotEmpty && !RegExp(r'^[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$').hasMatch(a)) out.add(AddonIssue('$p.accent', 'format warna hex, mis. "#F97316"'));
      final String mu = _s(m['music']);
      if (mu.isNotEmpty && !mu.toLowerCase().endsWith('.mp3')) out.add(AddonIssue('$p.music', 'gunakan file .mp3 agar bisa diputar di semua perangkat', error: false));
    },
  );

  /// Urutan tampil di editor (game paling sering dibuat).
  static final List<AddonModuleType> types = [game, content, skin];

  // ------------------------------------------------------------------ cek antar-materi
  /// Dipanggil AddonValidator.validateAll untuk engine "play".
  static void crossCheck(List<Map<String, dynamic>> modules, List<AddonIssue> out, {Set<String> existingIds = const {}}) {
    final Map<String, List<Map<String, dynamic>>> bank = {for (final String b in banks) b: <Map<String, dynamic>>[]};
    final Set<String> gameIds = <String>{};
    int skins = 0;
    for (final Map<String, dynamic> m in modules) {
      switch ('${m['type']}') {
        case 'play_content':
          for (final String b in banks) {
            bank[b]!.addAll(_maps(m[b]));
          }
        case 'play_game':
          gameIds.add('${m['id']}');
        case 'play_skin':
          skins++;
      }
    }
    if (gameIds.isEmpty) out.add(const AddonIssue('materi', 'addon "play" belum punya materi "play_game"', error: false));
    if (skins > 1) out.add(const AddonIssue('materi', 'materi "play_skin" lebih dari satu — hanya yang pertama dipakai', error: false));
    for (int i = 0; i < modules.length; i++) {
      final Map<String, dynamic> m = modules[i];
      if ('${m['type']}' != 'play_game') continue;
      final String p = 'materi[$i] (${m['id']})';
      final String req = _s(m['requires']);
      if (req.isNotEmpty && !gameIds.contains(req)) {
        out.add(AddonIssue('$p.requires', existingIds.contains(req) ? 'game "$req" harus AKTIF saat terbit' : 'game "$req" tidak ada', error: !existingIds.contains(req)));
      }
      final AddonPlayTemplate? t = template('${m['template']}');
      if (t == null || t.bank.isEmpty) continue;
      final String field = const {'sequences': 'rounds', 'odd_one_out': 'rounds', 'catch': 'rounds'}[t.bank] ?? t.bank;
      if (m.containsKey(field) || (m['data'] is Map && (m['data'] as Map).containsKey(field))) continue; // diisi langsung
      final (String from, List<String> tags) = parseSource(m['source'], t.bank);
      final List<Map<String, dynamic>> items = (bank[from] ?? const []).where((x) => tags.isEmpty || _tags(x).any(tags.contains)).toList();
      final bool canDerive = from == t.bank || (derivable[t.bank]?.contains(from) ?? false);
      if (!canDerive) {
        out.add(AddonIssue('$p.source', '"${t.label}" memakai bank "${t.bank}" — tidak bisa dibuat dari "$from"'));
      } else if (items.isEmpty) {
        out.add(AddonIssue('$p.source', 'bank "$from"${tags.isEmpty ? '' : ' bertag ${tags.join(', ')}'} masih kosong di materi aktif'));
      } else if (from == t.bank && items.length < t.minItems) {
        out.add(AddonIssue('$p.source', '"${t.label}" butuh minimal ${t.minItems} isi (sekarang ${items.length})', error: false));
      }
    }
  }

  // ------------------------------------------------------------------ import paket utuh
  /// true bila JSON berformat paket pintu tunggal ({ content, games, skin }).
  static bool isPack(Map<String, dynamic> m) => m['games'] is List || m['content'] is Map;

  /// Pecah paket utuh menjadi materi superadmin: play_skin, play_content, play_game.
  static List<Map<String, dynamic>> modulesFromPack(Map<String, dynamic> m) {
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
    final String base = _s((m['manifest'] as Map?)?['id']).isEmpty ? 'paket' : _s((m['manifest'] as Map?)?['id']);
    final dynamic skin = m['skin'];
    if (skin is Map && skin.isNotEmpty) {
      out.add({'type': 'play_skin', 'id': 'tampilan', 'title': 'Tampilan', ...skin.cast<String, dynamic>()});
    }
    final dynamic content = m['content'];
    if (content is Map && content.isNotEmpty) {
      out.add({'type': 'play_content', 'id': 'bank_$base', 'title': 'Bank konten', ...content.cast<String, dynamic>()});
    }
    for (final Map<String, dynamic> g in _maps(m['games'])) {
      out.add({...g, 'type': 'play_game', if (_s(g['title']).isEmpty) 'title': _s(g['id'])});
    }
    return out;
  }

  // ------------------------------------------------------------------ aset per level
  /// Tandai aset "lazy" saat paket dibuat. Aset yang dipakai play_skin atau
  /// play_content biasa ikut terunduh saat Pasang; sisanya (dipakai game,
  /// atau play_content dengan "lazy": true) diunduh saat game dibuka.
  static Map<String, Map<String, dynamic>> markLazy(List<Map<String, dynamic>> modules, Map<String, Map<String, dynamic>> assets) {
    final Set<String> eager = <String>{};
    final Map<String, Set<String>> byGame = <String, Set<String>>{};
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
      final String type = '${m['type']}';
      if (type == 'play_skin' || (type == 'play_content' && m['lazy'] != true)) {
        walk(m, eager.add);
      } else if (type == 'play_game') {
        walk(m, (a) => (byGame[a] ??= <String>{}).add('${m['id']}'));
      }
    }
    return {
      for (final MapEntry<String, Map<String, dynamic>> e in assets.entries)
        e.key: {
          ...e.value,
          if (!eager.contains(e.key)) 'lazy': true,
          if (!eager.contains(e.key) && (byGame[e.key]?.length ?? 0) == 1) 'group': byGame[e.key]!.first,
        },
    };
  }
}
