import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../model/marketplace/ebook/public_ebook_category_model.dart';
import '../../../../model/marketplace/ebook/public_ebook_model.dart';
import '../../../../reference/firebase_reference.dart';
import '../../../../widget/notification_widget.dart';

class PublicEbookFormController extends GetxController {
  final PublicEbookModel? editingEbook;
  final dbRefs = Get.find<FirestoreReferences>();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  PublicEbookFormController({this.editingEbook});

  final formKey = GlobalKey<FormState>();

  // --- Text Controllers ---
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final authorCtrl = TextEditingController();
  final publisherCtrl = TextEditingController();
  final isbnCtrl = TextEditingController();
  final editionCtrl = TextEditingController();
  final totalPagesCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  // --- File URL Controllers ---
  final pdfUrlCtrl = TextEditingController();
  final epubUrlCtrl = TextEditingController();
  final previewUrlCtrl = TextEditingController();

  // --- Dynamic Category State ---
  RxList<PublicEbookCategoryModel> ebookCategories = <PublicEbookCategoryModel>[].obs;
  Rxn<PublicEbookCategoryModel> selectedCategoryObj = Rxn<PublicEbookCategoryModel>();

  // --- Format & Config ---
  RxString selectedFormat = 'pdf'.obs; // 'pdf', 'epub', 'both'
  RxString selectedLanguage = 'id'.obs;

  RxBool isFree = false.obs;
  RxBool isPremium = false.obs; // 🔹 Akses Premium
  RxBool isPublished = true.obs;
  RxBool isLoading = false.obs;

  // --- File Tracking (Cover) ---
  Rx<XFile?> selectedCoverFile = Rx<XFile?>(null);
  String? existingCoverUrl;

  // --- File Tracking (Upload Progress) ---
  RxBool upLoadingPdf = false.obs;
  RxDouble uploadPdfProgress = 0.0.obs;

  RxBool upLoadingEpub = false.obs;
  RxDouble uploadEpubProgress = 0.0.obs;

  RxBool upLoadingPreview = false.obs;
  RxDouble uploadPreviewProgress = 0.0.obs;

  int? currentFileSizeInBytes;

  RxString successMessage = ''.obs;
  RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();

    if (editingEbook != null) {
      titleCtrl.text = editingEbook!.title ?? '';
      descCtrl.text = editingEbook!.description ?? '';
      authorCtrl.text = editingEbook!.author ?? '';
      publisherCtrl.text = editingEbook!.publisher ?? '';
      isbnCtrl.text = editingEbook!.isbn ?? '';
      editionCtrl.text = editingEbook!.edition ?? '';
      totalPagesCtrl.text = editingEbook!.totalPages?.toString() ?? '';
      priceCtrl.text = editingEbook!.price?.toString() ?? '';

      pdfUrlCtrl.text = editingEbook!.pdfUrl ?? '';
      epubUrlCtrl.text = editingEbook!.epubUrl ?? '';
      previewUrlCtrl.text = editingEbook!.previewUrl ?? '';
      currentFileSizeInBytes = editingEbook!.fileSizeInBytes;

      selectedFormat.value = editingEbook!.format ?? 'pdf';
      selectedLanguage.value = editingEbook!.language ?? 'id';

      isFree.value = editingEbook!.isFree ?? false;
      isPremium.value = editingEbook!.isPremium ?? false; // 🔹 Inisialisasi isPremium
      isPublished.value = editingEbook!.status == 'published';
      existingCoverUrl = editingEbook!.coverImage;
    }
  }

  // ==========================================
  // DYNAMIC CATEGORY LOGIC
  // ==========================================
  Future<void> fetchCategories() async {
    try {
      final snap = await dbRefs.ebookCategoryRef.orderBy('name').get();
      ebookCategories.value = snap.docs.map((d) => PublicEbookCategoryModel.fromFirestore(d)).toList();

      if (editingEbook?.categoryId != null) {
        selectedCategoryObj.value = ebookCategories.firstWhereOrNull((c) => c.id == editingEbook!.categoryId);
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    }
  }

  Future<void> addCategory(String name, BuildContext context) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;

    try {
      final docRef = await dbRefs.ebookCategoryRef.add({
        'name': trimmedName,
        'created_at': FieldValue.serverTimestamp(),
      });
      final newCat = PublicEbookCategoryModel(id: docRef.id, name: trimmedName);
      ebookCategories.add(newCat);
      ebookCategories.sort((a, b) => a.name.compareTo(b.name));
      NotificationWidget(title: 'Success', description: 'Category added').success(context);
    } catch (e) {
      NotificationWidget(title: 'Error', description: 'Failed to add category').error(context);
    }
  }

  Future<void> editCategory(String id, String newName, BuildContext context) async {
    final trimmedName = newName.trim();
    if (trimmedName.isEmpty) return;

    try {
      await dbRefs.ebookCategoryRef.doc(id).update({'name': trimmedName});
      final index = ebookCategories.indexWhere((c) => c.id == id);
      if (index != -1) {
        ebookCategories[index] = PublicEbookCategoryModel(id: id, name: trimmedName);
        ebookCategories.sort((a, b) => a.name.compareTo(b.name));
      }
      if (selectedCategoryObj.value?.id == id) {
        selectedCategoryObj.value = ebookCategories[index];
      }
      NotificationWidget(title: 'Success', description: 'Category updated').success(context);
    } catch (e) {
      NotificationWidget(title: 'Error', description: 'Failed to update category').error(context);
    }
  }

  Future<void> deleteCategory(String id, BuildContext context) async {
    try {
      await dbRefs.ebookCategoryRef.doc(id).delete();
      ebookCategories.removeWhere((c) => c.id == id);
      if (selectedCategoryObj.value?.id == id) selectedCategoryObj.value = null;
      NotificationWidget(title: 'Success', description: 'Category deleted').success(context);
    } catch (e) {
      NotificationWidget(title: 'Error', description: 'Failed to delete category').error(context);
    }
  }

  // ==========================================
  // UPLOAD & SAVE LOGIC
  // ==========================================
  Future<void> pickCoverImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (image != null) selectedCoverFile.value = image;
  }

  Future<String> _uploadImageToStorage(XFile file) async {
    final fileName = 'ebook_covers/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    final storageRef = _storage.ref().child(fileName);
    final Uint8List bytes = await file.readAsBytes();
    final metadata = SettableMetadata(contentType: file.mimeType ?? 'image/jpeg');

    final uploadTask = await storageRef.putData(bytes, metadata);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> uploadEbookAsset(
    BuildContext context, {
    required List<String> allowedExtensions,
    required RxBool loadingIndicator,
    required RxDouble progressIndicator,
    required TextEditingController targetUrlCtrl,
    bool isMainFile = false,
  }) async {
    try {
      loadingIndicator.value = true;
      progressIndicator.value = 0.0;

      PlatformFile? file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: allowedExtensions);

      if (file == null) {
        loadingIndicator.value = false;
        return;
      }

      final int fileSize = file.lengthSync() ?? 0;
      final int maxSize = 50 * 1024 * 1024; // Limit 50 MB
      if (fileSize > maxSize) {
        NotificationWidget(title: 'Error', description: 'File size exceeds 50MB limit').error(context);
        loadingIndicator.value = false;
        return;
      }

      final Uint8List fileBytes = await file.readAsBytes();

      if (isMainFile) currentFileSizeInBytes = fileSize;

      final ext = file.extension ?? allowedExtensions.first;
      final mimeType = ext == 'pdf' ? 'application/pdf' : 'application/epub+zip';
      final path = 'public_ebooks/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final ref = FirebaseStorage.instance.ref(path);

      ref
          .putData(fileBytes, SettableMetadata(contentType: mimeType))
          .snapshotEvents
          .listen(
            (TaskSnapshot snapshot) {
              progressIndicator.value = (snapshot.bytesTransferred / snapshot.totalBytes * 100).clamp(0, 100);
            },
            onError: (e) {
              NotificationWidget(title: 'Error', description: 'Error during upload: $e').error(context);
              loadingIndicator.value = false;
            },
            onDone: () async {
              targetUrlCtrl.text = await ref.getDownloadURL();
              NotificationWidget(title: 'Success', description: 'File uploaded successfully').success(context);
              loadingIndicator.value = false;
              progressIndicator.value = 0.0;
            },
          );
    } catch (e) {
      NotificationWidget(title: 'Error', description: 'Error picking file: $e').error(context);
      loadingIndicator.value = false;
      progressIndicator.value = 0.0;
    }
  }

  List<String> _generateSearchIndex(String title, String author) {
    List<String> words = [];
    words.addAll(title.toLowerCase().split(RegExp(r'\s+')));
    words.addAll(author.toLowerCase().split(RegExp(r'\s+')));
    return words.where((w) => w.isNotEmpty).toSet().toList();
  }

  Future<bool> saveEbook() async {
    if (!formKey.currentState!.validate()) return false;

    if (selectedCategoryObj.value == null) {
      errorMessage.value = "Please select a Category.";
      return false;
    }

    if (selectedFormat.value == 'pdf' || selectedFormat.value == 'both') {
      if (pdfUrlCtrl.text.isEmpty) {
        errorMessage.value = "PDF File URL is required for the selected format.";
        return false;
      }
    }
    if (selectedFormat.value == 'epub' || selectedFormat.value == 'both') {
      if (epubUrlCtrl.text.isEmpty) {
        errorMessage.value = "EPUB File URL is required for the selected format.";
        return false;
      }
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      String? finalCoverUrl = existingCoverUrl;
      if (selectedCoverFile.value != null) {
        finalCoverUrl = await _uploadImageToStorage(selectedCoverFile.value!);
      }

      final double price = double.tryParse(priceCtrl.text) ?? 0.0;
      final int totalPages = int.tryParse(totalPagesCtrl.text) ?? 0;
      final statusString = isPublished.value ? 'published' : 'draft';

      if (editingEbook != null && editingEbook!.id != null) {
        // UPDATE
        final updateData = {
          'title': titleCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'author': authorCtrl.text.trim(),
          'publisher': publisherCtrl.text.trim(),
          'isbn': isbnCtrl.text.trim(),
          'edition': editionCtrl.text.trim(),
          'total_pages': totalPages,
          'price': price,
          'is_free': isFree.value,
          'is_premium': isPremium.value, // 🔹 Update is_premium
          'category_id': selectedCategoryObj.value!.id,
          'category_name': selectedCategoryObj.value!.name,
          'format': selectedFormat.value,
          'language': selectedLanguage.value,
          'pdf_url': pdfUrlCtrl.text.trim(),
          'epub_url': epubUrlCtrl.text.trim(),
          'preview_url': previewUrlCtrl.text.trim(),
          'file_size_in_bytes': currentFileSizeInBytes,
          'status': statusString,
          'search_index': _generateSearchIndex(titleCtrl.text, authorCtrl.text),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (finalCoverUrl != null) updateData['cover_image'] = finalCoverUrl;
        await dbRefs.ebookRef.doc(editingEbook!.id).update(updateData);
        successMessage.value = "Ebook metadata updated successfully!";
      } else {
        // CREATE
        final newEbook = PublicEbookModel(
          title: titleCtrl.text.trim(),
          description: descCtrl.text.trim(),
          author: authorCtrl.text.trim(),
          publisher: publisherCtrl.text.trim(),
          isbn: isbnCtrl.text.trim(),
          edition: editionCtrl.text.trim(),
          totalPages: totalPages,
          price: price,
          isFree: isFree.value,
          isPremium: isPremium.value, // 🔹 Inisialisasi isPremium baru
          categoryId: selectedCategoryObj.value!.id,
          categoryName: selectedCategoryObj.value!.name,
          format: selectedFormat.value,
          language: selectedLanguage.value,
          pdfUrl: pdfUrlCtrl.text.trim(),
          epubUrl: epubUrlCtrl.text.trim(),
          previewUrl: previewUrlCtrl.text.trim(),
          fileSizeInBytes: currentFileSizeInBytes,
          coverImage: finalCoverUrl,
          status: statusString,
          searchIndex: _generateSearchIndex(titleCtrl.text, authorCtrl.text),
        );

        await dbRefs.ebookRef.add(newEbook.toFirestore(exceptNull: true));
        successMessage.value = "New ebook published successfully!";
      }
      return true;
    } catch (e) {
      errorMessage.value = "An error occurred while saving.";
      debugPrint("Error saving ebook: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
