import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================================
// ADDON LAB & GAME — MODEL (teraschool / superadmin)
// Koleksi:
//   addons/{addonId}                      → AddonModel (dibaca Skulhub)
//   addons/{addonId}/modules/{moduleId}   → AddonModuleModel (materi JSON, hanya superadmin)
//   addons/{addonId}/assets/{assetId}     → AddonAssetModel (gambar/audio/GLB/GeoJSON)
//   addons/{addonId}/releases/{version}   → AddonReleaseModel (riwayat terbit)
//   setting/addon_settings                → AddonSettingsModel (saklar "Gratiskan semua")
// ============================================================================

/// Pilihan akses addon (bisa diganti kapan saja dari superadmin).
class AddonAccess {
  static const String free = 'free'; // semua user login
  static const String premium = 'premium'; // hanya user berlangganan
  static const String freeUntil = 'free_until'; // gratis s.d. tanggal, lalu otomatis Premium

  static const List<String> all = [free, premium, freeUntil];

  static String label(String a) => const {free: 'Gratis', premium: 'Premium', freeUntil: 'Gratis s.d. tanggal'}[a] ?? a;
}

/// Sumber isi addon.
class AddonContentSource {
  static const String builtin = 'builtin'; // simulasi ada di kode engine Skulhub — cukup diaktifkan
  static const String package = 'package'; // isi dari materi JSON yang diunggah
}

/// Identitas kurikulum Materi Bab.
class AddonCurriculum {
  static const String defaultKurikulum = 'Kurikulum Merdeka';
  static const List<String> grades = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'];

  /// Fase Kurikulum Merdeka menurut kelas (A: 1–2, B: 3–4, C: 5–6, D: 7–9, E: 10, F: 11–12).
  static String faseOf(String kelas) {
    final int k = int.tryParse(kelas.trim()) ?? 0;
    if (k <= 0) return '';
    if (k <= 2) return 'A';
    if (k <= 4) return 'B';
    if (k <= 6) return 'C';
    if (k <= 9) return 'D';
    if (k == 10) return 'E';
    return 'F';
  }

  /// Jenjang menurut kelas.
  static String levelOf(String kelas) {
    final int k = int.tryParse(kelas.trim()) ?? 0;
    if (k <= 0) return '';
    return k <= 6 ? 'SD' : (k <= 9 ? 'SMP' : 'SMA/SMK');
  }
}

/// Jenis addon (menentukan ikon, label, dan pengelompokan di Explore Skulhub).
class AddonType {
  static const String lab = 'lab';
  static const String game = 'game';
  static const String ecourse = 'ecourse';
  static const String tutorial = 'tutorial';
  static const String quiz = 'quiz';
  static const String flashcard = 'flashcard';
  static const String chapter = 'chapter'; // Paket Materi: banyak bab, engine per materi
  static const String arena = 'arena'; // Arena: ajang bertanding (duel, kuis langsung, balapan, …)

  static const List<String> all = [chapter, arena, lab, game, ecourse, tutorial, quiz, flashcard];

  static String label(String? t) => const {
        lab: 'Lab Interaktif',
        game: 'Game Edukasi',
        ecourse: 'E-Course',
        tutorial: 'Tutorial',
        quiz: 'Kuis & Latihan',
        flashcard: 'Flashcard',
        chapter: 'Paket Materi',
        arena: 'Arena',
      }[t] ??
      'Addon';

  static String short(String? t) => const {lab: 'LAB', game: 'GAME', ecourse: 'E-COURSE', tutorial: 'TUTORIAL', quiz: 'KUIS', flashcard: 'FLASHCARD', chapter: 'PAKET', arena: 'ARENA'}[t] ?? 'ADDON';

  static String description(String? t) => const {
        lab: 'Simulasi / eksperimen interaktif',
        game: 'Permainan belajar dengan skor',
        ecourse: 'Kursus berbab: pelajaran, video, kuis per bab',
        tutorial: 'Panduan langkah demi langkah',
        quiz: 'Bank soal & latihan bernilai',
        flashcard: 'Kartu hafalan bolak-balik',
        chapter: 'Berisi banyak bab; tiap bab berisi bacaan, lab, latihan, game, dan kuis (engine per materi)',
        arena: 'Ajang bertanding: duel, lawan komputer, kuis langsung, balapan, cerdas cermat + papan peringkat',
      }[t] ??
      '';
}

class AddonSubject {
  static const String physics = 'physics';
  static const String chemistry = 'chemistry';
  static const String math = 'math';
  static const String history = 'history';
  static const String english = 'english';
  static const String biology = 'biology';
  static const String geography = 'geography';
  static const String indonesian = 'indonesian';
  static const String informatics = 'informatics';
  static const String general = 'general';

  static const List<String> all = [physics, chemistry, biology, math, history, geography, english, indonesian, informatics, general];

  static String label(String? s) => const {
        physics: 'Fisika',
        chemistry: 'Kimia',
        math: 'Matematika',
        history: 'Sejarah',
        english: 'Bahasa Inggris',
        biology: 'Biologi',
        geography: 'Geografi',
        indonesian: 'Bahasa Indonesia',
        informatics: 'Informatika',
        general: 'Umum',
      }[s] ??
      'Lainnya';
}

Timestamp? _ts(dynamic v) {
  if (v is Timestamp) return v;
  if (v is int) return Timestamp.fromMillisecondsSinceEpoch(v);
  return null;
}

List<String> _strList(dynamic v) => v is List ? v.map((e) => '$e').toList() : const <String>[];

// ============================================================================
// ADDON
// ============================================================================
class AddonModel {
  final String? id; // slug, mis. "english_vocab_basic" (dipakai juga sebagai id paket)
  final String? title;
  final String? subtitle;
  final String? description;
  final String? coverImage;

  final String type; // 'lab' | 'game'
  final String? subject;
  final String? engine;
  final String contentSource; // AddonContentSource.*
  final int engineMinVersion;

  // --- akses ---
  final String access; // AddonAccess.*
  final Timestamp? freeUntil;
  final List<String> enabledSchools; // disiapkan untuk aktivasi per sekolah (kosong = semua)
  final List<String> disabledBuiltin; // id materi bawaan engine yang disembunyikan
  final List<String> packagePreview; // judul materi tambahan pada rilis terakhir
  final List<String> packageIds;

  // --- paket terbit ---
  final String? version;
  final String? packagePath;
  final int? packageSize;
  final String? checksum;
  final int contentCount;
  final List<String> contentPreview;
  final List<String> contentIds;
  final String? changelog;
  final bool pendingChanges; // ada materi yang diubah tetapi belum diterbitkan
  final Timestamp? publishedAt;

  // --- kurikulum (Materi Bab) ---
  final String? kurikulum;
  final String? fase;
  final int? semester;
  final int? chapterNo;
  final int chapterCount; // jumlah bab di paket terbit (Paket Materi)
  final String? chapterTitle;
  final List<String> objectives; // tujuan pembelajaran

  // --- metadata ---
  final List<String> gradeLevels;
  final List<String> tags;
  final String status; // 'draft' | 'published' | 'archived'
  final int totalInstalls;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AddonModel({
    this.id,
    this.title,
    this.subtitle,
    this.description,
    this.coverImage,
    this.type = 'lab',
    this.subject,
    this.engine,
    this.contentSource = AddonContentSource.package,
    this.engineMinVersion = 1,
    this.access = AddonAccess.premium,
    this.freeUntil,
    this.enabledSchools = const [],
    this.disabledBuiltin = const [],
    this.packagePreview = const [],
    this.packageIds = const [],
    this.version,
    this.packagePath,
    this.packageSize,
    this.checksum,
    this.contentCount = 0,
    this.contentPreview = const [],
    this.contentIds = const [],
    this.changelog,
    this.pendingChanges = false,
    this.publishedAt,
    this.kurikulum,
    this.fase,
    this.semester,
    this.chapterNo,
    this.chapterCount = 0,
    this.chapterTitle,
    this.objectives = const [],
    this.gradeLevels = const [],
    this.tags = const [],
    this.status = 'draft',
    this.totalInstalls = 0,
    this.createdAt,
    this.updatedAt,
  });

  /// Addon format lama (satu engine paket per addon) — tidak dipakai lagi, sebaiknya dihapus.
  bool get isLegacy => !isChapter && !isArena && !isBuiltin && !isRecipeLab;
  /// Lab Interaktif: percobaan dari resep JSON (paket).
  bool get isRecipeLab => engine == 'dynamic_lab';
  bool get isArena => engine == 'arena';
  bool get isBuiltin => contentSource == AddonContentSource.builtin;
  bool get isChapter => engine == 'roadmap';

  /// Kelas pertama (Materi Bab hanya satu kelas).
  String get kelas => gradeLevels.isEmpty ? '' : gradeLevels.first;

  /// Identitas yang ikut di paket terbit (dibaca layar roadmap Skulhub).
  Map<String, dynamic> get curriculum => {
        if ((kurikulum ?? '').isNotEmpty) 'kurikulum': kurikulum,
        if ((subject ?? '').isNotEmpty) 'mapel': AddonSubject.label(subject),
        if (kelas.isNotEmpty) 'kelas': kelas,
        if ((fase ?? '').isNotEmpty) 'fase': fase,
        if (semester != null) 'semester': '$semester',
        if (chapterNo != null) 'bab_no': '$chapterNo',
        if ((chapterTitle ?? '').isNotEmpty) 'bab': chapterTitle,
        if (objectives.isNotEmpty) 'tujuan': objectives,
      };
  bool get isGame => type == AddonType.game;
  String get typeLabel => AddonType.label(type);
  bool get isPublished => status == 'published';
  String get subjectLabel => AddonSubject.label(subject);

  /// Akses yang berlaku saat ini (memperhitungkan "Gratiskan semua" & batas tanggal).
  String effectiveAccess({bool forceFreeAll = false, DateTime? now}) {
    if (forceFreeAll) return AddonAccess.free;
    if (access == AddonAccess.freeUntil) {
      final DateTime t = now ?? DateTime.now();
      return (freeUntil != null && t.isBefore(freeUntil!.toDate())) ? AddonAccess.free : AddonAccess.premium;
    }
    return access;
  }

  factory AddonModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> d = doc.exists ? (doc.data() as Map<String, dynamic>? ?? {}) : {};
    // kompatibel dengan data lama (is_free / is_premium)
    String access = d['access'] as String? ?? '';
    if (access.isEmpty) access = (d['is_free'] == true && d['is_premium'] != true) ? AddonAccess.free : AddonAccess.premium;
    return AddonModel(
      id: d['id'] as String? ?? doc.id,
      title: d['title'] as String?,
      subtitle: d['subtitle'] as String?,
      description: d['description'] as String?,
      coverImage: d['cover_image'] as String?,
      type: d['type'] as String? ?? 'lab',
      subject: d['subject'] as String?,
      engine: d['engine'] as String?,
      contentSource: d['content_source'] as String? ?? AddonContentSource.package,
      engineMinVersion: (d['engine_min_version'] as num?)?.toInt() ?? 1,
      access: access,
      freeUntil: _ts(d['free_until']),
      enabledSchools: _strList(d['enabled_schools']),
      disabledBuiltin: _strList(d['disabled_builtin']),
      packagePreview: _strList(d['package_preview']),
      packageIds: _strList(d['package_ids']),
      version: d['version'] as String?,
      packagePath: d['package_path'] as String?,
      packageSize: (d['package_size'] as num?)?.toInt(),
      checksum: d['checksum_sha256'] as String?,
      contentCount: (d['content_count'] as num?)?.toInt() ?? 0,
      contentPreview: _strList(d['content_preview']),
      contentIds: _strList(d['content_ids']),
      changelog: d['changelog'] as String?,
      pendingChanges: d['pending_changes'] as bool? ?? false,
      publishedAt: _ts(d['published_at']),
      kurikulum: d['kurikulum'] as String?,
      fase: d['fase'] as String?,
      semester: (d['semester'] as num?)?.toInt(),
      chapterNo: (d['chapter_no'] as num?)?.toInt(),
      chapterCount: (d['chapter_count'] as num?)?.toInt() ?? 0,
      chapterTitle: d['chapter_title'] as String?,
      objectives: _strList(d['objectives']),
      gradeLevels: _strList(d['grade_levels']),
      tags: _strList(d['tags']),
      status: d['status'] as String? ?? 'draft',
      totalInstalls: (d['total_installs'] as num?)?.toInt() ?? 0,
      createdAt: _ts(d['created_at']),
      updatedAt: _ts(d['updated_at']),
    );
  }

  /// Field akses (ditulis bersama is_free/is_premium agar Skulhub Fase 1 tetap jalan).
  static Map<String, dynamic> accessFields(String access, Timestamp? freeUntil) => {
        'access': access,
        'free_until': access == AddonAccess.freeUntil ? freeUntil : null,
        'is_free': access == AddonAccess.free,
        'is_premium': access != AddonAccess.free,
      };

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'description': description,
        'cover_image': coverImage,
        'type': type,
        'subject': subject,
        'engine': engine,
        'content_source': contentSource,
        'engine_min_version': engineMinVersion,
        ...accessFields(access, freeUntil),
        'enabled_schools': enabledSchools,
        'kurikulum': kurikulum,
        'fase': fase,
        'semester': semester,
        'chapter_no': chapterNo,
        'chapter_title': chapterTitle,
        'objectives': objectives,
        'grade_levels': gradeLevels,
        'tags': tags,
        'status': status,
        'total_installs': totalInstalls,
        'content_count': contentCount,
        'pending_changes': pendingChanges,
        'created_at': createdAt ?? FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };

  AddonModel copyWith({String? status, String? access, Timestamp? freeUntil, bool clearFreeUntil = false}) => AddonModel(
        id: id,
        title: title,
        subtitle: subtitle,
        description: description,
        coverImage: coverImage,
        type: type,
        subject: subject,
        engine: engine,
        contentSource: contentSource,
        engineMinVersion: engineMinVersion,
        access: access ?? this.access,
        freeUntil: clearFreeUntil ? null : (freeUntil ?? this.freeUntil),
        enabledSchools: enabledSchools,
        disabledBuiltin: disabledBuiltin,
        packagePreview: packagePreview,
        packageIds: packageIds,
        version: version,
        packagePath: packagePath,
        packageSize: packageSize,
        checksum: checksum,
        contentCount: contentCount,
        contentPreview: contentPreview,
        contentIds: contentIds,
        changelog: changelog,
        pendingChanges: pendingChanges,
        publishedAt: publishedAt,
        kurikulum: kurikulum,
        fase: fase,
        semester: semester,
        chapterNo: chapterNo,
        chapterCount: chapterCount,
        chapterTitle: chapterTitle,
        objectives: objectives,
        gradeLevels: gradeLevels,
        tags: tags,
        status: status ?? this.status,
        totalInstalls: totalInstalls,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  /// 1 bila [a] > [b], -1 bila lebih kecil, 0 bila sama.
  static int compareVersion(String? a, String? b) {
    List<int> p(String? v) => (v ?? '0').split('.').map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    final List<int> x = p(a), y = p(b);
    for (int i = 0; i < 3; i++) {
      final int xi = i < x.length ? x[i] : 0, yi = i < y.length ? y[i] : 0;
      if (xi != yi) return xi > yi ? 1 : -1;
    }
    return 0;
  }

  /// Versi berikutnya: kind = 'major' | 'minor' | 'patch'.
  static String nextVersion(String? current, String kind) {
    if (current == null || current.isEmpty) return '1.0.0';
    final List<int> v = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    while (v.length < 3) {
      v.add(0);
    }
    if (kind == 'major') return '${v[0] + 1}.0.0';
    if (kind == 'patch') return '${v[0]}.${v[1]}.${v[2] + 1}';
    return '${v[0]}.${v[1] + 1}.0';
  }

  static String formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '—';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Slug id dari judul: "Kosakata Bergambar!" → "kosakata_bergambar".
  static String slugify(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
}

// ============================================================================
// MATERI (satu JSON per dokumen)
// ============================================================================
class AddonModuleModel {
  final String id; // id materi (dari JSON "id")
  final String type; // mis. "vocab_theme"
  final String title;
  final int order;
  final String status; // 'published' | 'draft'
  /// Isi JSON disimpan sebagai TEKS agar persis sama (angka, array bertingkat, urutan kunci)
  /// dan tidak terkena batasan tipe Firestore. Null bila disimpan di Storage ([dataPath]).
  final String? dataJson;
  final String? dataPath; // path Storage untuk JSON besar (> ±700 KB)
  final int size; // byte JSON
  final String? summary; // ringkasan, mis. "12 kata"
  /// Paket Materi: id bab tempat materi ini berada ('' = materi tingkat paket / bukan bab).
  final String chapter;
  final Timestamp? updatedAt;

  AddonModuleModel({required this.id, required this.type, required this.title, this.order = 0, this.status = 'published', this.dataJson, this.dataPath, this.size = 0, this.summary, this.chapter = '', this.updatedAt});

  /// Materi ini adalah BAB (wadah materi).
  bool get isChapter => type == 'roadmap_chapter';

  bool get isActive => status == 'published';

  Map<String, dynamic>? get data {
    if (dataJson == null) return null;
    final dynamic j = jsonDecode(dataJson!);
    return j is Map ? j.cast<String, dynamic>() : null;
  }

  factory AddonModuleModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> d = doc.exists ? (doc.data() as Map<String, dynamic>? ?? {}) : {};
    return AddonModuleModel(
      id: d['id'] as String? ?? doc.id,
      type: d['type'] as String? ?? '',
      title: d['title'] as String? ?? doc.id,
      order: (d['order'] as num?)?.toInt() ?? 0,
      status: d['status'] as String? ?? 'published',
      dataJson: d['data_json'] as String?,
      dataPath: d['data_path'] as String?,
      size: (d['size'] as num?)?.toInt() ?? 0,
      summary: d['summary'] as String?,
      chapter: d['chapter'] as String? ?? '',
      updatedAt: _ts(d['updated_at']),
    );
  }
}

// ============================================================================
// ASET & RILIS & PENGATURAN
// ============================================================================
class AddonAssetModel {
  final String id;
  final String path; // path relatif yang dipakai di JSON, mis. "assets/apple.png"
  final String storagePath;
  final String? url;
  final int size;
  final String? contentType;
  final Timestamp? createdAt;

  AddonAssetModel({required this.id, required this.path, required this.storagePath, this.url, this.size = 0, this.contentType, this.createdAt});

  factory AddonAssetModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> d = doc.exists ? (doc.data() as Map<String, dynamic>? ?? {}) : {};
    return AddonAssetModel(
      id: doc.id,
      path: d['path'] as String? ?? '',
      storagePath: d['storage_path'] as String? ?? '',
      url: d['url'] as String?,
      size: (d['size'] as num?)?.toInt() ?? 0,
      contentType: d['content_type'] as String?,
      createdAt: _ts(d['created_at']),
    );
  }
}

class AddonReleaseModel {
  final String version;
  final String? changelog;
  final String? packagePath;
  final int packageSize;
  final String? checksum;
  final int moduleCount;
  final String? createdBy;
  final Timestamp? createdAt;

  AddonReleaseModel({required this.version, this.changelog, this.packagePath, this.packageSize = 0, this.checksum, this.moduleCount = 0, this.createdBy, this.createdAt});

  factory AddonReleaseModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> d = doc.exists ? (doc.data() as Map<String, dynamic>? ?? {}) : {};
    return AddonReleaseModel(
      version: d['version'] as String? ?? doc.id,
      changelog: d['changelog'] as String?,
      packagePath: d['package_path'] as String?,
      packageSize: (d['package_size'] as num?)?.toInt() ?? 0,
      checksum: d['checksum_sha256'] as String?,
      moduleCount: (d['module_count'] as num?)?.toInt() ?? 0,
      createdBy: d['created_by'] as String?,
      createdAt: _ts(d['created_at']),
    );
  }
}

class AddonSettingsModel {
  final bool forceFreeAll;
  const AddonSettingsModel({this.forceFreeAll = false});
  factory AddonSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final Map<String, dynamic> d = doc.exists ? (doc.data() as Map<String, dynamic>? ?? {}) : {};
    return AddonSettingsModel(forceFreeAll: d['force_free_all'] as bool? ?? false);
  }
}
