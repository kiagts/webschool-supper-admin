// ============================================================================
// KATALOG ENGINE ADDON (harus sama dengan engine_registry di Skulhub)
// Setiap engine menentukan: mata pelajaran, jenis addon, sumber isi
// (bawaan / paket), DAFTAR MATERI BAWAAN (untuk lab), jenis materi tambahan
// yang diterima, template JSON, dan aturan validasinya.
// ============================================================================

import 'dart:convert';

import 'addon_game_types.dart';
import 'addon_model.dart';
import 'addon_pack.dart';
import 'addon_play.dart';
import 'addon_arena.dart';
import 'addon_roadmap.dart';
import 'lab_scene_format.dart';

typedef AddonModuleCheck = void Function(Map<String, dynamic> m, String path, List<AddonIssue> out);

class AddonModuleType {
  final String id; // nilai "type" di JSON
  final String label;
  final String description;
  final Map<String, dynamic> template;
  final AddonModuleCheck? check;
  final String Function(Map<String, dynamic> m)? summary;
  const AddonModuleType({required this.id, required this.label, required this.description, required this.template, this.check, this.summary});
}

/// Satu materi yang sudah ada di dalam kode engine (lab bawaan).
class AddonBuiltinItem {
  final String id, title, category;
  const AddonBuiltinItem(this.id, this.title, this.category);
}

class AddonEngineSpec {
  final String id;
  final String name;
  final String subject;
  final String defaultType; // AddonType.*
  final String contentSource; // builtin | package
  final int version; // versi engine minimal yang dibutuhkan paket
  final String description;
  final List<AddonModuleType> moduleTypes; // jenis materi (tambahan) yang bisa diunggah
  final List<AddonBuiltinItem> builtinContents; // materi bawaan engine
  final String? defaultAddonId; // id addon saat diaktifkan dari kartu "Lab Bawaan"
  final String? defaultTitle;
  final String? defaultSubtitle;
  const AddonEngineSpec({
    required this.id,
    required this.name,
    required this.subject,
    required this.defaultType,
    required this.contentSource,
    required this.description,
    required this.moduleTypes,
    this.builtinContents = const [],
    this.version = 1,
    this.defaultAddonId,
    this.defaultTitle,
    this.defaultSubtitle,
  });

  bool get isBuiltin => contentSource == AddonContentSource.builtin;
  AddonModuleType? moduleType(String? id) {
    for (final AddonModuleType t in moduleTypes) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Kategori materi bawaan sesuai urutan kemunculan.
  List<String> get builtinCategories {
    final List<String> out = <String>[];
    for (final AddonBuiltinItem i in builtinContents) {
      if (!out.contains(i.category)) out.add(i.category);
    }
    return out;
  }
}

class AddonEngines {
  static final List<AddonEngineSpec> all = [
    // ======================================================== LAB BAWAAN
    AddonEngineSpec(
      id: 'physics_sim',
      name: 'Lab Fisika',
      subject: AddonSubject.physics,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_fisika',
      defaultTitle: 'Lab Fisika',
      defaultSubtitle: '17 percobaan: mekanika, gelombang & optik, termodinamika, listrik & magnet',
      description: 'Simulasi interaktif dengan slider parameter, grafik, rumus, dan lembar kerja. Materi tambahan opsional: preset percobaan & kuis.',
      moduleTypes: [_experimentPreset, _quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('glbb', 'Gerak Lurus (GLB & GLBB)', 'Mekanika'),
        AddonBuiltinItem('parabola', 'Gerak Parabola', 'Mekanika'),
        AddonBuiltinItem('newton', 'Hukum Newton: Bidang Miring', 'Mekanika'),
        AddonBuiltinItem('melingkar', 'Gerak Melingkar Beraturan', 'Mekanika'),
        AddonBuiltinItem('bandul', 'Bandul Sederhana', 'Mekanika'),
        AddonBuiltinItem('pegas', 'Getaran Pegas (Hukum Hooke)', 'Mekanika'),
        AddonBuiltinItem('tumbukan', 'Momentum & Tumbukan', 'Mekanika'),
        AddonBuiltinItem('archimedes', 'Hukum Archimedes', 'Mekanika'),
        AddonBuiltinItem('gelombang', 'Gelombang pada Tali', 'Gelombang & Optik'),
        AddonBuiltinItem('doppler', 'Efek Doppler', 'Gelombang & Optik'),
        AddonBuiltinItem('optik', 'Lensa & Cermin', 'Gelombang & Optik'),
        AddonBuiltinItem('snellius', 'Pembiasan Cahaya (Snellius)', 'Gelombang & Optik'),
        AddonBuiltinItem('kalor', 'Kalor & Perubahan Wujud', 'Termodinamika'),
        AddonBuiltinItem('gas', 'Gas Ideal (PV = nRT)', 'Termodinamika'),
        AddonBuiltinItem('rangkaian', 'Rangkaian Listrik (Hukum Ohm)', 'Listrik & Magnet'),
        AddonBuiltinItem('induksi', 'Induksi Elektromagnetik (Faraday)', 'Listrik & Magnet'),
        AddonBuiltinItem('fotolistrik', 'Efek Fotolistrik', 'Fisika Modern'),
      ],
    ),
    AddonEngineSpec(
      id: 'chem_lab',
      name: 'Lab Kimia',
      subject: AddonSubject.chemistry,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_kimia',
      defaultTitle: 'Lab Kimia',
      defaultSubtitle: 'Rak zat virtual, reaksi beranimasi, tabel periodik, molekul 3D',
      description: 'Campurkan zat di rak virtual: hasil reaksi, persamaan ion, pengamatan, dan keselamatan. Materi tambahan opsional: preset percobaan & kuis.',
      moduleTypes: [_experimentPreset, _quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('rak_zat', 'Rak Zat & Reaksi Bebas', 'Laboratorium'),
        AddonBuiltinItem('pembakaran', 'Reaksi Pembakaran (H₂, CH₄, Mg)', 'Jenis Reaksi'),
        AddonBuiltinItem('logam_air', 'Logam Alkali + Air', 'Jenis Reaksi'),
        AddonBuiltinItem('pendesakan', 'Pendesakan Logam (Deret Volta)', 'Jenis Reaksi'),
        AddonBuiltinItem('logam_asam', 'Logam + Asam', 'Jenis Reaksi'),
        AddonBuiltinItem('pengendapan', 'Reaksi Pengendapan (AgCl, PbI₂, Cu(OH)₂)', 'Jenis Reaksi'),
        AddonBuiltinItem('netralisasi', 'Asam–Basa & Netralisasi', 'Jenis Reaksi'),
        AddonBuiltinItem('karbonat', 'Karbonat + Asam (CO₂)', 'Jenis Reaksi'),
        AddonBuiltinItem('katalis', 'Katalis (H₂O₂ + MnO₂)', 'Laju Reaksi'),
        AddonBuiltinItem('dekomposisi', 'Dekomposisi Termal (CaCO₃, NaHCO₃)', 'Laju Reaksi'),
        AddonBuiltinItem('elektrolisis', 'Elektrolisis Air', 'Elektrokimia'),
        AddonBuiltinItem('uji_makanan', 'Uji Bahan Makanan (Amilum, Benedict, Biuret)', 'Biokimia'),
        AddonBuiltinItem('wujud_zat', 'Perubahan Wujud & Titik Didih', 'Materi'),
        AddonBuiltinItem('tabel_periodik', 'Tabel Periodik & Konfigurasi Elektron', 'Struktur Atom'),
        AddonBuiltinItem('molekul_3d', 'Bentuk Molekul 3D', 'Struktur Atom'),
        AddonBuiltinItem('penyetaraan', 'Penyetaraan Persamaan Reaksi', 'Stoikiometri'),
      ],
    ),
    AddonEngineSpec(
      id: 'bio_lab',
      name: 'Lab Biologi',
      subject: AddonSubject.biology,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_biologi',
      defaultTitle: 'Lab Biologi',
      defaultSubtitle: '16 percobaan + model anatomi 3D: tumbuhan, sel, genetika, ekologi, tubuh manusia',
      description: 'Simulasi biologi interaktif dan model anatomi 3D (GLB) yang bisa diputar & diurai. Materi tambahan opsional: preset, model 3D, kuis.',
      moduleTypes: [_experimentPreset, _model3d, _quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('pertumbuhan', 'Pertumbuhan Tanaman', 'Tumbuhan'),
        AddonBuiltinItem('fotosintesis', 'Fotosintesis (Percobaan Ingenhousz)', 'Tumbuhan'),
        AddonBuiltinItem('jaringan_tumbuhan', 'Jaringan & Anatomi Tumbuhan', 'Tumbuhan'),
        AddonBuiltinItem('struktur_sel', 'Struktur Sel', 'Sel & Molekuler'),
        AddonBuiltinItem('osmosis', 'Osmosis & Plasmolisis', 'Sel & Molekuler'),
        AddonBuiltinItem('enzim', 'Kerja Enzim Katalase', 'Sel & Molekuler'),
        AddonBuiltinItem('pembelahan', 'Pembelahan Sel (Mitosis & Meiosis)', 'Sel & Molekuler'),
        AddonBuiltinItem('sintesis_protein', 'Sintesis Protein', 'Sel & Molekuler'),
        AddonBuiltinItem('mendel', 'Persilangan Mendel', 'Genetika & Evolusi'),
        AddonBuiltinItem('seleksi_alam', 'Seleksi Alam (Ngengat Biston)', 'Genetika & Evolusi'),
        AddonBuiltinItem('predator_mangsa', 'Interaksi Predator–Mangsa', 'Ekologi'),
        AddonBuiltinItem('bakteri', 'Pertumbuhan Populasi Bakteri', 'Ekologi'),
        AddonBuiltinItem('jantung', 'Jantung & Peredaran Darah', 'Tubuh Manusia'),
        AddonBuiltinItem('pernapasan', 'Sistem Pernapasan', 'Tubuh Manusia'),
        AddonBuiltinItem('impuls_saraf', 'Impuls Saraf & Potensial Aksi', 'Tubuh Manusia'),
        AddonBuiltinItem('pencernaan', 'Sistem Pencernaan', 'Tubuh Manusia'),
        AddonBuiltinItem('anatomi_3d', 'Model Anatomi 3D (organ dapat diurai)', 'Model 3D'),
      ],
    ),
    AddonEngineSpec(
      id: 'math_graph',
      name: 'Lab Matematika',
      subject: AddonSubject.math,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_matematika',
      defaultTitle: 'Lab Matematika',
      defaultSubtitle: 'Grafik fungsi, kalkulus visual, geometri, statistik & peluang',
      description: 'Gambar grafik dari rumus, geser parameter, lihat turunan/integral, konstruksi geometri, dan diagram statistik. Materi tambahan opsional: preset grafik & kuis.',
      moduleTypes: [_graphPreset, _quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('fungsi_linear', 'Fungsi Linear & Gradien', 'Fungsi'),
        AddonBuiltinItem('fungsi_kuadrat', 'Fungsi Kuadrat & Parabola', 'Fungsi'),
        AddonBuiltinItem('trigonometri', 'Grafik Trigonometri', 'Fungsi'),
        AddonBuiltinItem('eksponen_log', 'Eksponen & Logaritma', 'Fungsi'),
        AddonBuiltinItem('turunan', 'Turunan & Garis Singgung', 'Kalkulus'),
        AddonBuiltinItem('integral', 'Integral & Luas Daerah', 'Kalkulus'),
        AddonBuiltinItem('bangun_datar', 'Bangun Datar (luas & keliling)', 'Geometri'),
        AddonBuiltinItem('bangun_ruang', 'Bangun Ruang 3D (volume & jaring-jaring)', 'Geometri'),
        AddonBuiltinItem('transformasi', 'Transformasi Geometri', 'Geometri'),
        AddonBuiltinItem('vektor', 'Vektor & Resultan', 'Geometri'),
        AddonBuiltinItem('statistik', 'Statistik & Diagram Data', 'Statistika'),
        AddonBuiltinItem('peluang', 'Peluang & Simulasi Acak', 'Statistika'),
      ],
    ),
    AddonEngineSpec(
      id: 'history_globe',
      name: 'Lab Sejarah · Globe & Garis Waktu',
      subject: AddonSubject.history,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_sejarah',
      defaultTitle: 'Lab Sejarah',
      defaultSubtitle: 'Globe 3D: zaman geologi hingga masa kini, wilayah ±45 kerajaan & kekaisaran',
      description: 'Geser garis waktu dari Bumi lahir hingga 2025: benua bergeser, zaman es, wilayah kerajaan berubah, peristiwa penting. Materi tambahan opsional: peristiwa, wilayah (GeoJSON), kuis.',
      moduleTypes: [_historyEvent, _territory, _quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('hadean', 'Eon Hadean — Bumi lautan magma', 'Sejarah Bumi'),
        AddonBuiltinItem('arkean', 'Eon Arkean — benua purba & kehidupan pertama', 'Sejarah Bumi'),
        AddonBuiltinItem('proterozoikum', 'Proterozoikum — oksigen & Rodinia', 'Sejarah Bumi'),
        AddonBuiltinItem('kriogenium', 'Kriogenium — Bumi Bola Salju', 'Sejarah Bumi'),
        AddonBuiltinItem('kambrium', 'Ediakara & Kambrium — ledakan kehidupan', 'Sejarah Bumi'),
        AddonBuiltinItem('karbon', 'Ordovisium–Karbon — kehidupan naik ke darat', 'Sejarah Bumi'),
        AddonBuiltinItem('pangea', 'Permian–Trias — superbenua Pangea', 'Sejarah Bumi'),
        AddonBuiltinItem('jura', 'Jura — Pangea mulai pecah', 'Sejarah Bumi'),
        AddonBuiltinItem('kapur', 'Kapur — punahnya dinosaurus', 'Sejarah Bumi'),
        AddonBuiltinItem('paleogen', 'Paleogen — zaman mamalia', 'Sejarah Bumi'),
        AddonBuiltinItem('neogen', 'Neogen — leluhur manusia', 'Sejarah Bumi'),
        AddonBuiltinItem('pleistosen', 'Pleistosen — zaman es & Paparan Sunda', 'Prasejarah'),
        AddonBuiltinItem('neolitikum', 'Neolitikum & penyebaran Austronesia', 'Prasejarah'),
        AddonBuiltinItem('perunggu', 'Zaman Perunggu — peradaban awal', 'Dunia Kuno'),
        AddonBuiltinItem('besi', 'Zaman Besi', 'Dunia Kuno'),
        AddonBuiltinItem('klasik', 'Kekaisaran Klasik', 'Dunia Kuno'),
        AddonBuiltinItem('jalur_sutra', 'Romawi, Han & Jalur Sutra', 'Dunia Kuno'),
        AddonBuiltinItem('hindu_buddha', 'Kerajaan Hindu-Buddha awal Nusantara', 'Nusantara'),
        AddonBuiltinItem('sriwijaya', 'Sriwijaya & Mataram Kuno', 'Nusantara'),
        AddonBuiltinItem('singhasari', 'Kahuripan, Kediri & Singhasari', 'Nusantara'),
        AddonBuiltinItem('majapahit', 'Kemaharajaan Majapahit', 'Nusantara'),
        AddonBuiltinItem('kesultanan', 'Kesultanan Islam & datangnya Eropa', 'Nusantara'),
        AddonBuiltinItem('voc', 'VOC & kerajaan-kerajaan Nusantara', 'Kolonial'),
        AddonBuiltinItem('hindia_belanda', 'Hindia Belanda & perlawanan rakyat', 'Kolonial'),
        AddonBuiltinItem('kebangkitan', 'Kebangkitan Nasional', 'Indonesia Modern'),
        AddonBuiltinItem('jepang', 'Pendudukan Jepang & Proklamasi', 'Indonesia Modern'),
        AddonBuiltinItem('orde_lama', 'Revolusi & Orde Lama', 'Indonesia Modern'),
        AddonBuiltinItem('orde_baru', 'Orde Baru', 'Indonesia Modern'),
        AddonBuiltinItem('reformasi', 'Reformasi & dunia modern', 'Indonesia Modern'),
        AddonBuiltinItem('wilayah', 'Peta Wilayah ±45 Kerajaan & Kekaisaran', 'Peta'),
      ],
    ),
    AddonEngineSpec(
      id: 'english_grammar',
      name: 'Lab Bahasa Inggris',
      subject: AddonSubject.english,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.builtin,
      defaultAddonId: 'lab_bahasa_inggris',
      defaultTitle: 'Lab Bahasa Inggris',
      defaultSubtitle: 'Simulator tenses, grammar, reading & listening, speaking — dengan suara natural',
      description: 'Grammar interaktif, simulator tenses beranimasi, pengubah plural & kata kerja, reading berkaraoke, speaking dengan penilaian ucapan. Materi tambahan opsional: kuis.',
      moduleTypes: [_quizSet, ..._labScenes],
      builtinContents: [
        AddonBuiltinItem('tense_simulator', 'Simulator Tenses (adegan beranimasi)', 'Tenses'),
        AddonBuiltinItem('tense_timeline', 'Garis Waktu 12 Tenses', 'Tenses'),
        AddonBuiltinItem('sentence_builder', 'Susun Kalimat (drag & drop)', 'Grammar'),
        AddonBuiltinItem('passive', 'Kalimat Aktif → Pasif', 'Grammar'),
        AddonBuiltinItem('plural', 'Singular & Plural (kata apa saja)', 'Grammar'),
        AddonBuiltinItem('verb_forms', 'Kata Kerja V1–V2–V3 (120 irregular)', 'Grammar'),
        AddonBuiltinItem('preposition', 'Preposisi Tempat', 'Grammar'),
        AddonBuiltinItem('comparison', 'Perbandingan (-er/-est, more/most)', 'Grammar'),
        AddonBuiltinItem('reading', 'Reading & Listening (7 jenis teks)', 'Skills'),
        AddonBuiltinItem('speaking', 'Speaking & Dialog (penilaian ucapan)', 'Skills'),
      ],
    ),

    // ======================================================== BERBASIS MATERI
    AddonEngineSpec(
      id: 'play',
      name: 'Permainan & Kosakata (pintu tunggal)',
      subject: AddonSubject.general,
      defaultType: AddonType.game,
      contentSource: AddonContentSource.package,
      description: 'Satu engine untuk semua materi bermain: kosakata bergambar, 21 game edukasi, dan 5 arcade (Lari & Jawab, Tembak Jawaban, '
          'Keranjang, Labirin, Letus Balon). Isi bank konten sekali (play_content), lalu buat banyak game (play_game) darinya. '
          'Bisa per level dengan kunci, musik latar, dan gambar yang diunduh per level.',
      moduleTypes: AddonPlay.types,
    ),
    AddonEngineSpec(
      id: 'edu_games',
      name: 'Game Edukasi (20 jenis)',
      subject: AddonSubject.general,
      defaultType: AddonType.game,
      contentSource: AddonContentSource.package,
      description: 'TTS interaktif, Cari Kata, Susun Huruf, Tebak Kata, Isi Rumpang, Pasangkan, Urutkan, Kelompokkan, Benar–Salah, Kartu Memori, '
          'Cari yang Beda, Labeli Gambar, Tangkap Jawaban, Hitung Kilat, Tebak Gambar, Roda Soal, Kuis Kilat, Ular Tangga, Tangga Juara, '
          'dan Petualangan per level. Satu addon boleh berisi campuran game; satu daftar kata bisa dimainkan sebagai beberapa game.',
      moduleTypes: AddonGameTypes.all,
    ),
    AddonEngineSpec(
      id: 'english_vocab',
      name: 'Game Kosakata Bahasa Inggris',
      subject: AddonSubject.english,
      defaultType: AddonType.game,
      contentSource: AddonContentSource.package,
      description: 'Kartu bergambar, kuis dengar, kuis gambar, hujan gambar, pasangkan. Isi: tema kosakata.',
      moduleTypes: [_vocabTheme, _quizSet],
    ),
    AddonEngineSpec(
      id: 'ecourse',
      name: 'E-Course',
      subject: AddonSubject.general,
      defaultType: AddonType.ecourse,
      contentSource: AddonContentSource.package,
      description: 'Kursus berbab: tiap bab berisi pelajaran dengan teks, gambar, video, kotak info, kuis, dan tautan ke lab. Progres & nilai tersimpan.',
      moduleTypes: [_courseChapter, _quizSet],
    ),
    AddonEngineSpec(
      id: 'tutorial',
      name: 'Tutorial Langkah demi Langkah',
      subject: AddonSubject.general,
      defaultType: AddonType.tutorial,
      contentSource: AddonContentSource.package,
      description: 'Panduan praktik: langkah bernomor dengan gambar/video, tips, dan daftar periksa (checklist).',
      moduleTypes: [_tutorialGuide],
    ),
    AddonEngineSpec(
      id: 'quiz_set',
      name: 'Kuis & Latihan',
      subject: AddonSubject.general,
      defaultType: AddonType.quiz,
      contentSource: AddonContentSource.package,
      description: 'Bank soal pilihan ganda bergambar dengan pembahasan, mode latihan & ujian bertimer.',
      moduleTypes: [_quizSet],
    ),
    AddonEngineSpec(
      id: 'flashcard',
      name: 'Flashcard',
      subject: AddonSubject.general,
      defaultType: AddonType.flashcard,
      contentSource: AddonContentSource.package,
      description: 'Kartu hafalan bolak-balik (istilah, rumus, tanggal sejarah, kosakata) dengan pengulangan berjarak.',
      moduleTypes: [_flashcardDeck],
    ),
    // ======================================================== LAB INTERAKTIF (resep JSON)
    AddonEngineSpec(
      id: 'dynamic_lab',
      name: 'Lab Interaktif',
      subject: AddonSubject.general,
      defaultType: AddonType.lab,
      contentSource: AddonContentSource.package,
      defaultTitle: 'Lab Interaktif',
      defaultSubtitle: 'Percobaan beranimasi dari resep',
      description: 'Percobaan beranimasi dari resep JSON: rumus gerak, gambar SVG/WebP, komponen realistis, alat ukur, dan grafik. Percobaan baru tanpa update aplikasi.',
      moduleTypes: [..._labScenes, _quizSet],
    ),
    // ======================================================== ROADMAP (satu bab)
    AddonEngineSpec(
      id: 'roadmap',
      name: 'Paket Materi (banyak bab)',
      subject: AddonSubject.general,
      defaultType: AddonType.chapter,
      contentSource: AddonContentSource.package,
      description: 'Satu paket berisi banyak bab. Setiap bab berisi materi dengan engine sendiri: bacaan (ecourse), '
          'percobaan lab (lab_item), flashcard, game (play_game + bank play_content), dan kuis (quiz_set).',
      // jenis per engine diperiksa lewat AddonRoadmap.checkModule; daftar lengkap: AddonRoadmap.types
      moduleTypes: [AddonRoadmap.info, AddonRoadmap.labItem],
    ),
    AddonEngineSpec(
      id: 'arena',
      name: 'Arena (bertanding)',
      subject: AddonSubject.general,
      defaultType: AddonType.arena,
      contentSource: AddonContentSource.package,
      description: 'Set soal untuk bertanding: Duel Satu Layar, Lawan Komputer, Duel Online, Kuis Langsung, Bertahan Hidup, Balapan, Cerdas Cermat — dengan papan peringkat.',
      moduleTypes: [AddonArena.set, AddonArena.settings],
    ),
  ];

  /// Engine yang bisa dipilih saat MEMBUAT addon baru: Materi Bab + lab bawaan (alat mandiri).
  /// Engine materi lain (e-course, kuis, flashcard, game, …) dipilih per materi di dalam bab.
  static List<AddonEngineSpec> get creatableLabs => all.where((e) => e.isBuiltin || e.id == 'dynamic_lab').toList();

  /// Engine berisi percobaan dari resep saja (tanpa materi bawaan).
  static bool isRecipeLab(String? id) => id == 'dynamic_lab';

  static AddonEngineSpec? of(String? id) {
    for (final AddonEngineSpec e in all) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Engine bawaan (cukup diaktifkan, tanpa materi).
  static List<AddonEngineSpec> get builtins => all.where((e) => e.isBuiltin).toList();

  /// Field "Isi Materi" yang dibaca Skulhub untuk lab bawaan:
  /// materi bawaan yang aktif + materi tambahan dari rilis terakhir.
  static Map<String, dynamic> contentFields({
    AddonEngineSpec? engine,
    List<String> disabled = const [],
    List<String> packageTitles = const [],
    List<String> packageIds = const [],
    List<String>? packageCategories, // Paket Materi: "Bab N · judul" per materi
  }) {
    final List<AddonBuiltinItem> active = (engine?.builtinContents ?? const <AddonBuiltinItem>[]).where((i) => !disabled.contains(i.id)).toList();
    return {
      'disabled_builtin': disabled,
      'builtin_count': active.length,
      'package_preview': packageTitles,
      'package_ids': packageIds,
      'content_count': active.length + packageIds.length,
      'content_preview': [...active.map((i) => i.title), ...packageTitles],
      'content_ids': [...active.map((i) => i.id), ...packageIds],
      'content_categories': [
        ...active.map((i) => i.category),
        for (int i = 0; i < packageIds.length; i++) packageCategories != null && i < packageCategories.length ? packageCategories[i] : 'Materi Tambahan',
      ],
    };
  }

  // ---------------------------------------------------------------- bantu validasi
  static bool _isNonEmptyList(dynamic v) => v is List && v.isNotEmpty;
  static String _s(dynamic v) => '${v ?? ''}'.trim();

  static void _checkQuestion(dynamic q, String qp, List<AddonIssue> out) {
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

  // ---------------------------------------------------------------- jenis materi
  static final AddonModuleType _vocabTheme = AddonModuleType(
    id: 'vocab_theme',
    label: 'Tema kosakata',
    description: 'Daftar kata bergambar (emoji atau gambar) + arti + contoh kalimat.',
    template: {
      'type': 'vocab_theme',
      'id': 'fruits',
      'title': 'Fruits',
      'title_id': 'Buah-buahan',
      'emoji': '🍎',
      'words': [
        {'word': 'apple', 'ipa': '/ˈæpl/', 'meaning': 'apel', 'example': 'An apple a day keeps the doctor away.', 'emoji': '🍎'},
        {'word': 'banana', 'ipa': '/bəˈnɑːnə/', 'meaning': 'pisang', 'example': 'Monkeys love bananas.', 'emoji': '🍌'},
        {'word': 'orange', 'ipa': '/ˈɒrɪndʒ/', 'meaning': 'jeruk', 'example': 'I drink orange juice.', 'emoji': '🍊'},
        {'word': 'grape', 'ipa': '/ɡreɪp/', 'meaning': 'anggur', 'example': 'These grapes are sweet.', 'emoji': '🍇'},
      ],
      'games': ['cards', 'listen_quiz', 'picture_quiz', 'falling_pictures', 'memory_match'],
    },
    summary: (m) => '${(m['words'] as List?)?.length ?? 0} kata',
    check: (m, p, out) {
      final dynamic words = m['words'];
      if (!_isNonEmptyList(words)) {
        out.add(AddonIssue('$p.words', 'wajib berisi daftar kata'));
        return;
      }
      if ((words as List).length < 4) out.add(AddonIssue('$p.words', 'minimal 4 kata agar kuis & game bisa dimainkan', error: false));
      final Set<String> seen = <String>{};
      int noPic = 0;
      for (int i = 0; i < words.length; i++) {
        final dynamic w = words[i];
        final String wp = '$p.words[$i]';
        if (w is! Map) {
          out.add(AddonIssue(wp, 'harus berupa objek { "word": ..., "meaning": ... }'));
          continue;
        }
        final String word = _s(w['word']);
        if (word.isEmpty) out.add(AddonIssue('$wp.word', 'wajib diisi'));
        if (_s(w['meaning']).isEmpty) out.add(AddonIssue('$wp.meaning', 'arti bahasa Indonesia wajib diisi'));
        if (_s(w['emoji']).isEmpty && _s(w['image']).isEmpty) noPic++;
        if (word.isNotEmpty && !seen.add(word.toLowerCase())) out.add(AddonIssue('$wp.word', 'kata "$word" ganda', error: false));
      }
      if (noPic > 0) out.add(AddonIssue('$p.words', '$noPic kata tanpa "emoji"/"image" — kata itu tidak ikut game gambar', error: false));
    },
  );

  static final AddonModuleType _quizSet = AddonModuleType(
    id: 'quiz_set',
    label: 'Kumpulan kuis',
    description: 'Soal pilihan ganda: "answer" = indeks opsi benar (mulai 0). Opsional: waktu (detik), acak urutan.',
    template: {
      'type': 'quiz_set',
      'id': 'kuis_1',
      'title': 'Kuis 1',
      'time_limit_sec': 0,
      'shuffle': true,
      'questions': [
        {'q': 'Planet terbesar di tata surya adalah …', 'options': ['Mars', 'Jupiter', 'Bumi', 'Venus'], 'answer': 1, 'explanation': 'Jupiter memiliki diameter ±11 kali Bumi.', 'image': ''},
      ],
    },
    summary: (m) => '${(m['questions'] as List?)?.length ?? 0} soal',
    check: (m, p, out) {
      final dynamic qs = m['questions'];
      if (!_isNonEmptyList(qs)) {
        out.add(AddonIssue('$p.questions', 'wajib berisi daftar soal'));
        return;
      }
      for (int i = 0; i < (qs as List).length; i++) {
        _checkQuestion(qs[i], '$p.questions[$i]', out);
      }
    },
  );

  static final AddonModuleType _experimentPreset = AddonModuleType(
    id: 'experiment_preset',
    label: 'Preset percobaan',
    description: 'Membuka percobaan bawaan dengan nilai awal parameter, teori, tujuan, dan soal.',
    template: {
      'type': 'experiment_preset',
      'id': 'parabola_kelas10',
      'title': 'Gerak Parabola (Kelas 10)',
      'experiment': 'parabola',
      'params': {'v0': 20, 'angle': 45},
      'objective': 'Menentukan sudut elevasi yang menghasilkan jarak terjauh.',
      'theory_md': 'Gerak parabola adalah perpaduan GLB arah horizontal dan GLBB arah vertikal.',
      'steps': ['Atur v₀ = 20 m/s', 'Ubah sudut dari 15° sampai 75°', 'Catat jarak maksimum tiap sudut'],
      'quiz': [
        {'q': 'Sudut elevasi untuk jarak terjauh adalah …', 'options': ['30°', '45°', '60°'], 'answer': 1},
      ],
    },
    summary: (m) => 'percobaan: ${m['experiment'] ?? '-'}',
    check: (m, p, out) {
      if (_s(m['experiment']).isEmpty) out.add(AddonIssue('$p.experiment', 'isi id percobaan bawaan, mis. "parabola", "bandul", "fotosintesis" (lihat daftar Materi Bawaan)'));
      if (m['params'] != null && m['params'] is! Map) out.add(AddonIssue('$p.params', 'harus berupa objek { "nama": nilai }'));
      final dynamic q = m['quiz'];
      if (q is List) {
        for (int i = 0; i < q.length; i++) {
          _checkQuestion(q[i], '$p.quiz[$i]', out);
        }
      }
    },
  );

  // ---------------------------------------------------------------- percobaan dari resep
  static Map<String, dynamic> _tpl(String json) => (jsonDecode(json) as Map).cast<String, dynamic>();

  static void _labSceneCheck(Map<String, dynamic> m, String p, List<AddonIssue> out) => LabRecipe.check(m, p, out);

  static const String _labSceneDesc = 'Percobaan beranimasi dari resep JSON: parameter (slider), rumus gerak, objek gambar, komponen realistis, alat ukur, dan grafik. '
      'Gambar diambil dari tab Aset ("assets/..."). Panduan lengkap: README_LAB_DINAMIS.md.';

  /// Tiga template (id sama "lab_scene"): GLBB sederhana, bandul (seret), pemanasan air (komponen).
  static final List<AddonModuleType> _labScenes = [
    AddonModuleType(id: 'lab_scene', label: 'Percobaan interaktif (resep)', description: _labSceneDesc, template: _tpl(r'''{
  "type": "lab_scene",
  "id": "percobaan_baru",
  "title": "Gerak Lurus Berubah Beraturan",
  "category": "Mekanika",
  "description": "Mobil dipercepat dari keadaan diam.",
  "objective": "Mengamati hubungan percepatan, kecepatan, dan jarak.",
  "theory": "Pada GLBB, kecepatan bertambah sama besar setiap detik: v = v0 + a t, dan jarak s = v0 t + ½ a t².",
  "formulas": [
    "v = v₀ + a t",
    "s = v₀ t + ½ a t²"
  ],
  "steps": [
    "Atur percepatan.",
    "Tekan Jalan dan amati grafik kecepatan."
  ],
  "accent": "#3B82F6",
  "background": "light",
  "params": [
    {
      "key": "a",
      "label": "Percepatan",
      "unit": "m/s²",
      "min": 0,
      "max": 3,
      "step": 0.1,
      "value": 1,
      "restart": true
    },
    {
      "key": "v0",
      "label": "Kecepatan awal",
      "unit": "m/s",
      "min": 0,
      "max": 5,
      "step": 0.5,
      "value": 0,
      "restart": true
    }
  ],
  "state": {
    "x": {
      "init": 0,
      "rate": "v"
    },
    "v": {
      "init": "v0",
      "rate": "a"
    }
  },
  "stop_when": "x >= 40",
  "view": {
    "origin": [
      0.06,
      0.62
    ],
    "scale": "W/44"
  },
  "draw": [
    {
      "grid": {
        "step": 5
      }
    },
    {
      "rect": {
        "from": [
          -2,
          0
        ],
        "to": [
          44,
          -1.5
        ],
        "fill": "#94A3B8",
        "shade": "soft"
      }
    },
    {
      "line": {
        "from": [
          0,
          0.05
        ],
        "to": [
          40,
          0.05
        ],
        "stroke": "#64748B",
        "width": 1,
        "dash": [
          6,
          6
        ]
      }
    },
    {
      "text": {
        "at": [
          40,
          -0.8
        ],
        "text": "40 m",
        "size": 11,
        "color": "#475569"
      }
    },
    {
      "component": "cart",
      "at": [
        "x + 1.5",
        1.0
      ],
      "size": 3.2,
      "props": {
        "color": "#3B82F6",
        "roll": "-x/0.45"
      }
    },
    {
      "arrow": {
        "at": [
          "x + 3.2",
          1.2
        ],
        "vec": [
          "v*0.6",
          0
        ],
        "stroke": "#F59E0B",
        "width": 2.5,
        "label": "v = {v:1} m/s",
        "show": "v > 0.05"
      }
    }
  ],
  "readouts": [
    {
      "label": "Waktu",
      "value": "t",
      "unit": "s",
      "decimals": 1
    },
    {
      "label": "Kecepatan",
      "value": "v",
      "unit": "m/s",
      "decimals": 1
    },
    {
      "label": "Jarak",
      "value": "x",
      "unit": "m",
      "decimals": 1
    }
  ],
  "graph": {
    "title": "Kecepatan terhadap waktu",
    "x": "t",
    "series": [
      {
        "y": "v",
        "label": "v (m/s)"
      }
    ]
  },
  "quiz": [
    {
      "q": "Pada GLBB dengan a = 2 m/s² dari diam, kecepatan setelah 3 s adalah…",
      "options": [
        "6 m/s",
        "3 m/s",
        "9 m/s",
        "2 m/s"
      ],
      "answer": 0
    }
  ]
}'''), check: _labSceneCheck, summary: LabRecipe.summary),
    AddonModuleType(id: 'lab_scene', label: 'Contoh resep: bandul', description: 'Bandul yang bisa diseret, periode terukur vs teori, grafik sudut.', template: _tpl(r'''{
  "type": "lab_scene",
  "id": "bandul_baru",
  "title": "Bandul Sederhana",
  "category": "Mekanika",
  "description": "Atur panjang tali dan tempatnya, lalu seret bolanya.",
  "objective": "Menyelidiki pengaruh panjang tali dan gravitasi terhadap periode bandul.",
  "theory": "Untuk simpangan kecil, bandul berayun harmonis dengan periode T = 2π√(L/g). Massa bandul tidak memengaruhi periode. Makin panjang tali, makin lama satu ayunan. Makin besar gravitasi, makin cepat ayunannya.",
  "formulas": [
    "T = 2π √(L / g)",
    "f = 1 / T"
  ],
  "steps": [
    "Atur panjang tali, lalu amati gerak bandul.",
    "Seret bola untuk mengubah simpangan awal.",
    "Bandingkan periode terukur dengan periode teori.",
    "Pindahkan tempat ke Bulan dan amati perbedaannya."
  ],
  "accent": "#3B82F6",
  "background": "lab",
  "params": [
    {
      "key": "L",
      "label": "Panjang tali",
      "unit": "m",
      "min": 0.3,
      "max": 2.5,
      "step": 0.1,
      "value": 1.2,
      "restart": true
    },
    {
      "key": "a0",
      "label": "Simpangan awal",
      "unit": "°",
      "min": 5,
      "max": 60,
      "step": 1,
      "value": 20,
      "restart": true
    },
    {
      "key": "g",
      "label": "Tempat",
      "choices": [
        "Bumi",
        "Bulan",
        "Mars",
        "Jupiter"
      ],
      "values": [
        9.8,
        1.62,
        3.71,
        24.8
      ],
      "value": 0,
      "restart": true
    },
    {
      "key": "b",
      "label": "Gesekan udara",
      "min": 0,
      "max": 0.5,
      "step": 0.01,
      "value": 0.02
    }
  ],
  "state": {
    "th": {
      "init": "rad(a0)",
      "rate": "w"
    },
    "w": {
      "init": 0,
      "rate": "-g/L*sin(th) - b*w"
    },
    "n": 0,
    "tlast": 0,
    "Tukur": 0
  },
  "vars": {
    "x": "L*sin(th)",
    "y": "-L*cos(th)",
    "T": "2*pi*sqrt(L/g)"
  },
  "events": [
    {
      "cross": "w",
      "dir": "down",
      "do": {
        "Tukur": "n > 0 ? t - tlast : 0",
        "tlast": "t",
        "n": "n + 1"
      }
    }
  ],
  "view": {
    "origin": [
      0.5,
      0.1
    ],
    "scale": "0.8*H/2.9"
  },
  "draw": [
    {
      "rect": {
        "at": [
          0,
          0
        ],
        "w": 1.6,
        "h": 0.09,
        "anchor": [
          0.5,
          1
        ],
        "fill": "#94A3B8",
        "shade": "metal"
      }
    },
    {
      "line": {
        "from": [
          0,
          0
        ],
        "to": [
          0,
          "-L - 0.25"
        ],
        "stroke": "#475569",
        "width": 1,
        "dash": [
          4,
          5
        ]
      }
    },
    {
      "arc": {
        "at": [
          0,
          0
        ],
        "r": 0.42,
        "from": "-pi/2",
        "to": "-pi/2 + th",
        "stroke": "#F59E0B",
        "width": 1.6
      }
    },
    {
      "text": {
        "at": [
          "0.62*sin(th/2)",
          "-0.62*cos(th/2)"
        ],
        "text": "{abs(deg(th)):0}°",
        "size": 11,
        "color": "#FCD34D"
      }
    },
    {
      "trail": {
        "at": [
          "x",
          "y"
        ],
        "length": 45,
        "stroke": "#60A5FA",
        "width": 2.5
      }
    },
    {
      "line": {
        "from": [
          0,
          0
        ],
        "to": [
          "x",
          "y"
        ],
        "stroke": "#E2E8F0",
        "width": 1.6
      }
    },
    {
      "circle": {
        "at": [
          "x",
          "y"
        ],
        "r": 0.13,
        "fill": "#94A3B8",
        "shade": "sphere",
        "shadow": true,
        "drag": {
          "set": {
            "th": "atan2(px, -py)",
            "w": "0"
          },
          "release": {
            "n": "0",
            "Tukur": "0"
          },
          "hit": 38
        }
      }
    },
    {
      "circle": {
        "at": [
          0,
          0
        ],
        "r": 0.035,
        "fill": "#E2E8F0"
      }
    }
  ],
  "readouts": [
    {
      "label": "Sudut",
      "value": "deg(th)",
      "unit": "°",
      "decimals": 1
    },
    {
      "label": "Periode teori",
      "value": "T",
      "unit": "s",
      "decimals": 2
    },
    {
      "label": "Periode terukur",
      "value": "Tukur",
      "unit": "s",
      "decimals": 2,
      "show": "n > 1"
    },
    {
      "label": "Ayunan",
      "value": "max(n - 1, 0)",
      "decimals": 0
    }
  ],
  "graph": {
    "title": "Sudut terhadap waktu",
    "x": "t",
    "series": [
      {
        "y": "deg(th)",
        "label": "sudut (°)"
      }
    ],
    "window": 10
  }
}'''), check: _labSceneCheck, summary: LabRecipe.summary),
    AddonModuleType(id: 'lab_scene', label: 'Contoh resep: pemanasan air', description: 'Komponen api, gelas kimia, termometer, uap, dan grafik suhu.', template: _tpl(r'''{
  "type": "lab_scene",
  "id": "pemanasan_air_baru",
  "title": "Pemanasan & Pendidihan Air",
  "category": "Kalor",
  "description": "Kalor, suhu, dan perubahan wujud.",
  "objective": "Mengamati kenaikan suhu air saat dipanaskan dan peristiwa mendidih.",
  "theory": "Kalor yang diterima air menaikkan suhunya: Q = m c ΔT. Saat mencapai 100 °C (tekanan 1 atm), air mendidih. Selama mendidih suhu tetap, karena kalor dipakai untuk mengubah wujud air menjadi uap (kalor uap).",
  "formulas": [
    "Q = m c ΔT",
    "Q = m U",
    "c air = 4.200 J/kg°C"
  ],
  "steps": [
    "Atur besar api dan massa air.",
    "Nyalakan pembakar.",
    "Amati grafik suhu, terutama saat air mencapai 100 °C."
  ],
  "accent": "#F97316",
  "background": "lab",
  "consts": {
    "cair": 4200,
    "U": 2260000,
    "k": 30
  },
  "params": [
    {
      "key": "on",
      "label": "Pembakar menyala",
      "toggle": true,
      "value": 1
    },
    {
      "key": "P",
      "label": "Daya pembakar",
      "unit": "W",
      "min": 100,
      "max": 1000,
      "step": 50,
      "value": 500
    },
    {
      "key": "m0",
      "label": "Massa air awal",
      "unit": "kg",
      "min": 0.2,
      "max": 1,
      "step": 0.05,
      "value": 0.5,
      "restart": true
    }
  ],
  "state": {
    "T": {
      "init": 25,
      "rate": "on != 0 ? (T < 100 ? k*P/(max(mw, 0.02)*cair) : 0) : -0.03*(T - 25)"
    },
    "mw": {
      "init": "m0",
      "rate": "on != 0 && T >= 100 ? -k*P/U : 0"
    }
  },
  "events": [
    {
      "cross": "T - 99.9",
      "dir": "up",
      "message": "Air mendidih pada 100 °C — suhunya berhenti naik",
      "once": true
    }
  ],
  "stop_when": "mw <= 0.02",
  "view": {
    "origin": [
      0.5,
      0.64
    ],
    "scale": "min(W/5.4, H/4.4)"
  },
  "draw": [
    {
      "rect": {
        "from": [
          -3,
          -1.62
        ],
        "to": [
          3,
          -2.1
        ],
        "fill": "#92400E",
        "shade": "wood"
      }
    },
    {
      "line": {
        "from": [
          -0.75,
          -0.3
        ],
        "to": [
          -0.95,
          -1.62
        ],
        "stroke": "#475569",
        "width": 4
      }
    },
    {
      "line": {
        "from": [
          0.75,
          -0.3
        ],
        "to": [
          0.95,
          -1.62
        ],
        "stroke": "#475569",
        "width": 4
      }
    },
    {
      "rect": {
        "at": [
          0,
          -0.29
        ],
        "w": 1.8,
        "h": 0.05,
        "fill": "#94A3B8",
        "shade": "metal"
      }
    },
    {
      "component": "flame",
      "at": [
        0,
        -1.12
      ],
      "size": 0.5,
      "props": {
        "power": "on*(0.35 + 0.75*P/1000)",
        "hot": 0.85
      }
    },
    {
      "component": "beaker",
      "at": [
        0,
        0.56
      ],
      "size": 1.4,
      "props": {
        "level": "0.1 + 0.8*mw/1",
        "liquid": {
          "mix": [
            "#60A5FAAA",
            "#38BDF8AA",
            "#93C5FDAA"
          ],
          "t": "(T - 25)/75"
        },
        "bubbles": "T >= 100 ? 1 : max(0, (T - 75)/25)*0.4",
        "wave": "T >= 100 ? 2.5 : 1"
      }
    },
    {
      "component": "thermometer",
      "at": [
        0.42,
        0.95
      ],
      "size": 0.13,
      "props": {
        "value": "T",
        "min": 0,
        "max": 110
      }
    },
    {
      "particles": {
        "at": [
          0,
          1.45
        ],
        "rate": "on != 0 ? (T >= 100 ? 22 : (T > 85 ? 5 : 0)) : 0",
        "life": 2.4,
        "speed": 0.45,
        "angle": 90,
        "spread": 50,
        "size": 7,
        "size_end": 20,
        "gravity": [
          0,
          0.15
        ],
        "color": "#E2E8F0AA",
        "color_end": "#E2E8F000",
        "shape": "smoke",
        "max": 90
      }
    },
    {
      "text": {
        "at": [
          0.72,
          0.95
        ],
        "text": "{T:0} °C",
        "size": 12,
        "align": "left",
        "color": "#FCA5A5",
        "bold": true
      }
    }
  ],
  "readouts": [
    {
      "label": "Suhu air",
      "value": "T",
      "unit": "°C",
      "decimals": 1
    },
    {
      "label": "Massa air",
      "value": "mw*1000",
      "unit": "g",
      "decimals": 0
    },
    {
      "label": "Waktu sebenarnya",
      "value": "t*k/60",
      "unit": "menit",
      "decimals": 1
    },
    {
      "label": "Kalor diberikan",
      "value": "P*t*k/1000",
      "unit": "kJ",
      "decimals": 0,
      "show": "on != 0"
    }
  ],
  "graph": {
    "title": "Suhu terhadap waktu",
    "x": "t*k/60",
    "x_label": "waktu (menit)",
    "y_label": "°C",
    "y_min": 0,
    "y_max": 110,
    "series": [
      {
        "y": "T",
        "label": "suhu (°C)",
        "color": "#F97316"
      }
    ]
  }
}'''), check: _labSceneCheck, summary: LabRecipe.summary),
  ];

  static final AddonModuleType _graphPreset = AddonModuleType(
    id: 'graph_preset',
    label: 'Preset grafik',
    description: 'Fungsi yang digambar, rentang sumbu, slider parameter, teori, dan soal.',
    template: {
      'type': 'graph_preset',
      'id': 'fungsi_kuadrat_a',
      'title': 'Pengaruh nilai a pada parabola',
      'expressions': ['a*x^2 - 4*x + 3'],
      'range': {'x_min': -2, 'x_max': 6, 'y_min': -2, 'y_max': 8},
      'sliders': [
        {'name': 'a', 'min': -3, 'max': 3, 'value': 1, 'step': 0.1},
      ],
      'theory_md': 'Bila a > 0 parabola terbuka ke atas, bila a < 0 terbuka ke bawah.',
    },
    summary: (m) => '${(m['expressions'] as List?)?.length ?? 0} fungsi',
    check: (m, p, out) {
      if (!_isNonEmptyList(m['expressions'])) out.add(AddonIssue('$p.expressions', 'minimal satu fungsi, mis. ["x^2"]'));
    },
  );

  static final AddonModuleType _model3d = AddonModuleType(
    id: 'model_3d',
    label: 'Model 3D (GLB)',
    description: 'Model 3D yang bisa diputar & diurai. Unggah file .glb di tab Aset lalu rujuk path-nya.',
    template: {
      'type': 'model_3d',
      'id': 'ginjal',
      'title': 'Ginjal Manusia',
      'glb': 'assets/ginjal.glb',
      'description': 'Organ penyaring darah yang menghasilkan urine.',
      'parts': [
        {'name': 'Korteks', 'role': 'Tempat nefron menyaring darah'},
        {'name': 'Medula', 'role': 'Piramida ginjal, saluran pengumpul'},
      ],
      'credit': 'BodyParts3D, CC BY-SA 2.1 JP',
    },
    summary: (m) => _s(m['glb']),
    check: (m, p, out) {
      final String g = _s(m['glb']);
      if (g.isEmpty) out.add(AddonIssue('$p.glb', 'isi path file .glb, mis. "assets/ginjal.glb" (atau URL https)'));
      if (g.isNotEmpty && !g.toLowerCase().endsWith('.glb') && !g.startsWith('http')) out.add(AddonIssue('$p.glb', 'file harus berformat .glb', error: false));
    },
  );

  static final AddonModuleType _historyEvent = AddonModuleType(
    id: 'history_event',
    label: 'Peristiwa sejarah',
    description: 'Peristiwa di garis waktu & peta (tahun negatif = SM).',
    template: {
      'type': 'history_event',
      'id': 'sumpah_pemuda',
      'title': 'Sumpah Pemuda',
      'year': 1928,
      'date': '1928-10-28',
      'location': {'lat': -6.18, 'lng': 106.84, 'name': 'Batavia'},
      'description': 'Kongres Pemuda II menghasilkan ikrar satu tanah air, satu bangsa, satu bahasa.',
      'image': '',
      'quiz': [
        {'q': 'Sumpah Pemuda diikrarkan pada tahun …', 'options': ['1908', '1928', '1945'], 'answer': 1},
      ],
    },
    summary: (m) => 'tahun ${m['year'] ?? '-'}',
    check: (m, p, out) {
      if (m['year'] is! num) out.add(AddonIssue('$p.year', 'wajib berupa angka tahun (negatif untuk SM)'));
      final dynamic loc = m['location'];
      if (loc != null && (loc is! Map || loc['lat'] is! num || loc['lng'] is! num)) out.add(AddonIssue('$p.location', 'isi { "lat": angka, "lng": angka }'));
    },
  );

  static final AddonModuleType _territory = AddonModuleType(
    id: 'territory',
    label: 'Wilayah kerajaan',
    description: 'Perubahan wilayah per tahun dari file GeoJSON (unggah di tab Aset).',
    template: {
      'type': 'territory',
      'id': 'majapahit_detail',
      'title': 'Kerajaan Majapahit (detail)',
      'color': '#C2410C',
      'keyframes': [
        {'year': 1293, 'geojson': 'assets/majapahit_1293.geojson'},
        {'year': 1350, 'geojson': 'assets/majapahit_1350.geojson'},
      ],
    },
    summary: (m) => '${(m['keyframes'] as List?)?.length ?? 0} keyframe',
    check: (m, p, out) {
      if (!_isNonEmptyList(m['keyframes'])) out.add(AddonIssue('$p.keyframes', 'minimal satu keyframe { "year", "geojson" }'));
    },
  );

  // ---------------------------------------------------------------- E-COURSE
  static const Set<String> _blockTypes = {'text', 'image', 'video', 'audio', 'callout', 'quiz', 'lab', 'file', 'divider'};

  static final AddonModuleType _courseChapter = AddonModuleType(
    id: 'course_chapter',
    label: 'Bab e-course',
    description: 'Satu bab berisi beberapa pelajaran. Tiap pelajaran tersusun dari blok: text, image, video, audio, callout, quiz, lab, file, divider.',
    template: {
      'type': 'course_chapter',
      'id': 'bab_1',
      'title': 'Bab 1 · Pengenalan Gerak',
      'description': 'Memahami besaran gerak dan grafiknya.',
      'cover': '',
      'lessons': [
        {
          'id': 'bab1_pelajaran1',
          'title': 'Apa itu kecepatan?',
          'duration_min': 10,
          'blocks': [
            {'type': 'text', 'md': '**Kecepatan** adalah perpindahan per satuan waktu.\n\nRumus: v = s / t'},
            {'type': 'image', 'src': 'assets/kecepatan.png', 'caption': 'Ilustrasi mobil bergerak'},
            {'type': 'video', 'url': 'https://www.youtube.com/watch?v=XXXXXXXXXXX'},
            {'type': 'callout', 'style': 'tip', 'md': 'Satuan SI kecepatan adalah m/s.'},
            {'type': 'lab', 'addon': 'lab_fisika', 'experiment': 'glbb', 'label': 'Coba di Lab Fisika'},
            {'type': 'quiz', 'q': 'Mobil menempuh 100 m dalam 20 s. Kecepatannya …', 'options': ['2 m/s', '5 m/s', '20 m/s'], 'answer': 1, 'explanation': '100 / 20 = 5 m/s'},
          ],
        },
      ],
    },
    summary: (m) {
      final List lessons = (m['lessons'] as List?) ?? const [];
      return '${lessons.length} pelajaran';
    },
    check: (m, p, out) {
      final dynamic lessons = m['lessons'];
      if (!_isNonEmptyList(lessons)) {
        out.add(AddonIssue('$p.lessons', 'wajib berisi minimal satu pelajaran'));
        return;
      }
      final Set<String> ids = <String>{};
      for (int i = 0; i < (lessons as List).length; i++) {
        final dynamic l = lessons[i];
        final String lp = '$p.lessons[$i]';
        if (l is! Map) {
          out.add(AddonIssue(lp, 'harus berupa objek { "id", "title", "blocks" }'));
          continue;
        }
        final String lid = _s(l['id']);
        if (lid.isEmpty) out.add(AddonIssue('$lp.id', 'wajib diisi (untuk menyimpan progres)'));
        if (lid.isNotEmpty && !ids.add(lid)) out.add(AddonIssue('$lp.id', 'id pelajaran "$lid" ganda'));
        if (_s(l['title']).isEmpty) out.add(AddonIssue('$lp.title', 'wajib diisi'));
        final dynamic blocks = l['blocks'];
        if (!_isNonEmptyList(blocks)) {
          out.add(AddonIssue('$lp.blocks', 'wajib berisi minimal satu blok'));
          continue;
        }
        for (int j = 0; j < (blocks as List).length; j++) {
          final dynamic b = blocks[j];
          final String bp = '$lp.blocks[$j]';
          if (b is! Map) {
            out.add(AddonIssue(bp, 'harus berupa objek { "type": ... }'));
            continue;
          }
          final String t = _s(b['type']);
          if (!_blockTypes.contains(t)) {
            out.add(AddonIssue('$bp.type', 'jenis blok harus salah satu: ${_blockTypes.join(', ')}'));
            continue;
          }
          switch (t) {
            case 'text':
            case 'callout':
              if (_s(b['md']).isEmpty) out.add(AddonIssue('$bp.md', 'isi teks (markdown) wajib diisi'));
              break;
            case 'image':
            case 'audio':
            case 'file':
              if (_s(b['src']).isEmpty) out.add(AddonIssue('$bp.src', 'isi path aset ("assets/…") atau URL'));
              break;
            case 'video':
              if (_s(b['url']).isEmpty) out.add(AddonIssue('$bp.url', 'isi URL video (YouTube / mp4)'));
              break;
            case 'quiz':
              _checkQuestion(b, bp, out);
              break;
            case 'lab':
              if (_s(b['addon']).isEmpty) out.add(AddonIssue('$bp.addon', 'isi id addon lab, mis. "lab_fisika"'));
              break;
          }
        }
      }
    },
  );

  // ---------------------------------------------------------------- TUTORIAL
  static final AddonModuleType _tutorialGuide = AddonModuleType(
    id: 'tutorial_guide',
    label: 'Panduan tutorial',
    description: 'Langkah bernomor dengan gambar/video, tips, peringatan, dan checklist.',
    template: {
      'type': 'tutorial_guide',
      'id': 'membuat_rangkaian_seri',
      'title': 'Membuat Rangkaian Seri Sederhana',
      'level': 'pemula',
      'duration_min': 15,
      'tools': ['2 baterai 1,5 V', '1 lampu kecil', 'kabel', 'saklar'],
      'intro_md': 'Pada tutorial ini kamu akan merangkai lampu secara seri.',
      'steps': [
        {'title': 'Siapkan alat', 'body_md': 'Letakkan semua alat di meja.', 'image': 'assets/alat.png', 'tip': 'Pastikan baterai masih baru.'},
        {'title': 'Sambungkan kabel', 'body_md': 'Hubungkan kutub (+) baterai ke lampu.', 'video': '', 'warning': 'Jangan sentuh ujung kabel terbuka.'},
        {'title': 'Uji rangkaian', 'body_md': 'Tutup saklar dan amati lampu.', 'checklist': ['Lampu menyala', 'Tidak ada kabel panas']},
      ],
      'outro_md': 'Selamat! Rangkaian seri berhasil dibuat.',
      'quiz': [
        {'q': 'Pada rangkaian seri, jika satu lampu putus maka …', 'options': ['lampu lain tetap menyala', 'semua lampu padam'], 'answer': 1},
      ],
    },
    summary: (m) => '${(m['steps'] as List?)?.length ?? 0} langkah',
    check: (m, p, out) {
      final dynamic steps = m['steps'];
      if (!_isNonEmptyList(steps)) {
        out.add(AddonIssue('$p.steps', 'wajib berisi minimal satu langkah'));
        return;
      }
      for (int i = 0; i < (steps as List).length; i++) {
        final dynamic s = steps[i];
        final String sp = '$p.steps[$i]';
        if (s is! Map) {
          out.add(AddonIssue(sp, 'harus berupa objek { "title", "body_md" }'));
          continue;
        }
        if (_s(s['title']).isEmpty) out.add(AddonIssue('$sp.title', 'judul langkah wajib diisi'));
        if (_s(s['body_md']).isEmpty && _s(s['image']).isEmpty && _s(s['video']).isEmpty) out.add(AddonIssue(sp, 'isi minimal salah satu: body_md, image, atau video'));
        if (s['checklist'] != null && s['checklist'] is! List) out.add(AddonIssue('$sp.checklist', 'harus berupa daftar teks'));
      }
      final dynamic q = m['quiz'];
      if (q is List) {
        for (int i = 0; i < q.length; i++) {
          _checkQuestion(q[i], '$p.quiz[$i]', out);
        }
      }
    },
  );

  // ---------------------------------------------------------------- FLASHCARD
  static final AddonModuleType _flashcardDeck = AddonModuleType(
    id: 'flashcard_deck',
    label: 'Dek flashcard',
    description: 'Kartu depan (pertanyaan/istilah) & belakang (jawaban/penjelasan), opsional gambar & audio.',
    template: {
      'type': 'flashcard_deck',
      'id': 'rumus_fisika_dasar',
      'title': 'Rumus Fisika Dasar',
      'cards': [
        {'front': 'Rumus kecepatan', 'back': 'v = s / t', 'hint': 'jarak dibagi waktu'},
        {'front': 'Hukum II Newton', 'back': 'F = m · a', 'image': ''},
        {'front': 'Energi kinetik', 'back': 'Ek = ½ m v²'},
      ],
    },
    summary: (m) => '${(m['cards'] as List?)?.length ?? 0} kartu',
    check: (m, p, out) {
      final dynamic cards = m['cards'];
      if (!_isNonEmptyList(cards)) {
        out.add(AddonIssue('$p.cards', 'wajib berisi daftar kartu'));
        return;
      }
      for (int i = 0; i < (cards as List).length; i++) {
        final dynamic c = cards[i];
        final String cp = '$p.cards[$i]';
        if (c is! Map) {
          out.add(AddonIssue(cp, 'harus berupa objek { "front", "back" }'));
          continue;
        }
        if (_s(c['front']).isEmpty && _s(c['image']).isEmpty) out.add(AddonIssue('$cp.front', 'isi teks depan (atau gambar)'));
        if (_s(c['back']).isEmpty) out.add(AddonIssue('$cp.back', 'isi teks belakang'));
      }
    },
  );
}
