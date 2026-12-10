import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';
import '../../../../reference/firebase_reference.dart';

/// Jenis addon yang bisa dibuat.
class AddonFormKind {
  static const String chapter = 'chapter'; // Paket Materi — berisi banyak bab, engine per materi
  static const String arena = 'arena'; // Arena — ajang bertanding dengan set soal
  static const String lab = 'lab'; // Lab bawaan — alat lab mandiri
  static const String legacy = 'legacy'; // addon format lama (hanya untuk dibaca/dihapus)
}

/// Form PAKET. Bab & materi tidak diisi di sini, melainkan di "Kelola Materi".
class AddonFormController extends GetxController {
  final AddonModel? editingAddon;
  AddonFormController({this.editingAddon});

  final dbRefs = Get.find<FirestoreReferences>();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final formKey = GlobalKey<FormState>();

  // --- Text Controllers ---
  final idCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final subtitleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final subjectCtrl = TextEditingController(); // paket: mapel bebas diketik
  final gradesCtrl = TextEditingController(); // lab: jenjang bebas
  final tagsCtrl = TextEditingController();

  // --- Pilihan ---
  RxString kind = AddonFormKind.chapter.obs;
  RxString selectedEngine = 'roadmap'.obs; // lab: id engine lab bawaan
  RxString selectedSubject = AddonSubject.general.obs; // lab: id mapel
  RxString access = AddonAccess.free.obs;
  Rxn<Timestamp> freeUntil = Rxn<Timestamp>();
  RxBool isPublished = false.obs;
  RxBool isLoading = false.obs;

  // --- Cover ---
  Rx<XFile?> selectedCoverFile = Rx<XFile?>(null);
  String? existingCoverUrl;

  RxString successMessage = ''.obs;
  RxString errorMessage = ''.obs;

  bool get isEditing => editingAddon != null;
  bool get isChapter => kind.value == AddonFormKind.chapter;
  bool get isArena => kind.value == AddonFormKind.arena;

  /// Paket Materi & Arena: mapel diketik bebas, tanpa jenjang.
  bool get usesFreeSubject => isChapter || isArena;
  AddonEngineSpec? get engineSpec => AddonEngines.of(selectedEngine.value);

  @override
  void onInit() {
    super.onInit();
    final AddonModel? a = editingAddon;
    if (a == null) return;
    idCtrl.text = a.id ?? '';
    titleCtrl.text = a.title ?? '';
    subtitleCtrl.text = a.subtitle ?? '';
    descCtrl.text = a.description ?? '';
    gradesCtrl.text = a.gradeLevels.join(', ');
    tagsCtrl.text = a.tags.join(', ');
    selectedEngine.value = a.engine ?? '';
    selectedSubject.value = a.subject ?? AddonSubject.general;
    subjectCtrl.text = (a.subject ?? '').isEmpty ? '' : AddonSubject.label(a.subject);
    access.value = a.access;
    freeUntil.value = a.freeUntil;
    isPublished.value = a.isPublished;
    existingCoverUrl = a.coverImage;
    kind.value = a.isChapter ? AddonFormKind.chapter : (a.engine == 'arena' ? AddonFormKind.arena : (a.isBuiltin || a.isRecipeLab ? AddonFormKind.lab : AddonFormKind.legacy));
  }

  @override
  void onClose() {
    for (final TextEditingController c in [idCtrl, titleCtrl, subtitleCtrl, descCtrl, subjectCtrl, gradesCtrl, tagsCtrl]) {
      c.dispose();
    }
    super.onClose();
  }

  /// Ganti jenis addon (hanya saat membuat baru).
  void setKind(String k) {
    if (isEditing) return;
    kind.value = k;
    if (k == AddonFormKind.chapter) {
      selectedEngine.value = 'roadmap';
    } else if (k == AddonFormKind.arena) {
      selectedEngine.value = 'arena';
    } else {
      final List<AddonEngineSpec> labs = AddonEngines.creatableLabs;
      if (labs.isNotEmpty) onLabChanged(labs.first.id);
    }
  }

  /// Memilih lab bawaan otomatis mengisi mapel.
  void onLabChanged(String id) {
    if (isEditing) return;
    selectedEngine.value = id;
    final AddonEngineSpec? e = AddonEngines.of(id);
    if (e != null) selectedSubject.value = e.subject;
  }

  /// Mapel bebas → simpan id baku bila cocok dengan mapel yang dikenal (warna & ikon ikut), selain itu teks apa adanya.
  String get _subjectValue {
    final String t = subjectCtrl.text.trim();
    if (t.isEmpty) return AddonSubject.general;
    for (final String s in AddonSubject.all) {
      if (s == t.toLowerCase() || AddonSubject.label(s).toLowerCase() == t.toLowerCase()) return s;
    }
    return t;
  }

  /// Saran mapel (bisa diketuk) — tetap boleh mengetik mapel lain.
  List<String> get subjectSuggestions => [for (final String s in AddonSubject.all) if (s != AddonSubject.general) AddonSubject.label(s)];

  /// ID otomatis dari judul (lab: id bawaan lab), dibuat unik.
  Future<String> _generateId() async {
    final AddonEngineSpec? e = engineSpec;
    final String base = !usesFreeSubject && (e?.defaultAddonId ?? '').isNotEmpty ? e!.defaultAddonId! : AddonModel.slugify(titleCtrl.text);
    String id = base.isEmpty ? 'addon_${DateTime.now().millisecondsSinceEpoch}' : base;
    int i = 2;
    while ((await dbRefs.addonRef.doc(id).get()).exists) {
      id = '${base}_${i++}';
    }
    return id;
  }

  Future<void> pickCoverImage() async {
    final XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1600);
    if (image != null) selectedCoverFile.value = image;
  }

  Future<String> _uploadCover(XFile file) async {
    final Reference ref = _storage.ref().child('addon_covers/${DateTime.now().millisecondsSinceEpoch}_${file.name}');
    final Uint8List bytes = await file.readAsBytes();
    final TaskSnapshot snap = await ref.putData(bytes, SettableMetadata(contentType: file.mimeType ?? 'image/jpeg'));
    return snap.ref.getDownloadURL();
  }

  static List<String> _split(String s) => s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  List<String> _searchIndex(String subject) => [titleCtrl.text, subtitleCtrl.text, tagsCtrl.text, AddonSubject.label(subject)]
      .join(' ')
      .toLowerCase()
      .split(RegExp(r'[\s,·:]+'))
      .where((w) => w.length > 1)
      .toSet()
      .toList();

  Future<bool> saveAddon() async {
    if (!formKey.currentState!.validate()) return false;
    if (kind.value == AddonFormKind.legacy) {
      errorMessage.value = 'Addon format lama tidak bisa disunting. Hapus dari daftar addon, lalu buat ulang sebagai Paket Materi.';
      return false;
    }
    if (access.value == AddonAccess.freeUntil && freeUntil.value == null) {
      errorMessage.value = 'Pilih tanggal batas gratis.';
      return false;
    }
    final AddonEngineSpec? e = engineSpec;
    if (e == null) {
      errorMessage.value = 'Pilih lab bawaan.';
      return false;
    }
    isLoading.value = true;
    errorMessage.value = '';
    try {
      String id = AddonModel.slugify(idCtrl.text);
      if (!isEditing) {
        if (id.isEmpty) {
          id = await _generateId();
          idCtrl.text = id;
        } else if ((await dbRefs.addonRef.doc(id).get()).exists) {
          errorMessage.value = 'ID "$id" sudah dipakai addon lain. Ganti ID atau kosongkan agar dibuat otomatis.';
          return false;
        }
      } else {
        id = editingAddon!.id!;
      }
      String? cover = existingCoverUrl;
      if (selectedCoverFile.value != null) cover = await _uploadCover(selectedCoverFile.value!);

      // paket belum boleh tampil sebelum punya versi terbit
      bool publish = isPublished.value;
      final bool needsPackage = e.contentSource == AddonContentSource.package && (editingAddon?.packagePath ?? '').isEmpty;
      if (publish && needsPackage) {
        publish = false;
        successMessage.value = 'Disimpan sebagai draft — tambahkan bab & materi lalu Terbitkan versi agar tampil di Skulhub.';
      }
      final String subject = usesFreeSubject ? _subjectValue : selectedSubject.value;
      final Map<String, dynamic> data = {
        'id': id,
        'title': titleCtrl.text.trim(),
        'subtitle': subtitleCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'type': isChapter ? AddonType.chapter : (isArena ? AddonType.arena : AddonType.lab),
        'subject': subject,
        'engine': e.id,
        'content_source': e.contentSource,
        'engine_min_version': e.version,
        ...AddonModel.accessFields(access.value, freeUntil.value),
        'grade_levels': usesFreeSubject ? <String>[] : _split(gradesCtrl.text),
        'tags': _split(tagsCtrl.text),
        'status': publish ? 'published' : 'draft',
        'search_index': _searchIndex(subject),
        'updated_at': FieldValue.serverTimestamp(),
        if (cover != null) 'cover_image': cover,
      };
      if (isEditing) {
        await dbRefs.addonRef.doc(id).update(data);
        if (successMessage.value.isEmpty) successMessage.value = 'Addon berhasil diperbarui!';
      } else {
        await dbRefs.addonRef.doc(id).set({
          ...data,
          'created_at': FieldValue.serverTimestamp(),
          'total_installs': 0,
          ...AddonEngines.contentFields(engine: e.isBuiltin ? e : null),
          'pending_changes': false,
          'enabled_schools': <String>[],
          // lab bawaan langsung siap dipakai tanpa paket
          if (e.isBuiltin) 'version': '1.0.0',
        }, SetOptions(merge: true));
        if (successMessage.value.isEmpty) {
          successMessage.value = isChapter
              ? 'Paket dibuat — buka "Kelola materi" untuk menambah bab.'
              : (isArena
                  ? 'Arena dibuat — buka "Kelola materi" untuk menambah set soal.'
                  : (AddonEngines.isRecipeLab(e.id) ? 'Lab Interaktif dibuat — buka "Kelola materi" untuk menambah percobaan.' : 'Lab bawaan dibuat!'));
        }
      }
      return true;
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat menyimpan.';
      debugPrint('Error saving addon: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
