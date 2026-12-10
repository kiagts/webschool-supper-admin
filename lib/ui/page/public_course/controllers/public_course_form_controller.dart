import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../model/marketplace/course/public_course_model.dart';
import '../../../../reference/firebase_reference.dart';

class PublicCourseFormController extends GetxController {
  final PublicCourseModel? editingCourse;
  final dbRefs = Get.find<FirestoreReferences>();
  final FirebaseStorage _storage = FirebaseStorage.instance;

  PublicCourseFormController({this.editingCourse});

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final instructorCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final estimatedDurationCtrl = TextEditingController();

  RxString selectedLevel = 'Beginner'.obs;
  RxString selectedCategory = 'Technology'.obs;
  RxBool isFree = false.obs;
  RxBool isPublished = true.obs;
  RxBool isLoading = false.obs;

  Rx<XFile?> selectedImageFile = Rx<XFile?>(null);
  String? existingThumbnailUrl;

  RxString successMessage = ''.obs;
  RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (editingCourse != null) {
      titleCtrl.text = editingCourse!.title ?? '';
      descCtrl.text = editingCourse!.description ?? '';
      instructorCtrl.text = editingCourse!.instructorName ?? '';
      priceCtrl.text = editingCourse!.price?.toString() ?? '';
      estimatedDurationCtrl.text = editingCourse!.estimatedDuration ?? '';

      selectedLevel.value = editingCourse!.level ?? 'Beginner';
      selectedCategory.value = editingCourse!.category ?? 'Technology';
      isFree.value = editingCourse!.isFree ?? false;
      isPublished.value = editingCourse!.status == 'published';
      existingThumbnailUrl = editingCourse!.thumbnail;
    }
  }

  Future<void> pickThumbnail() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (image != null) {
      selectedImageFile.value = image;
    }
  }

  Future<String> _uploadImageToStorage(XFile file) async {
    final fileName = 'course_thumbnails/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
    final storageRef = _storage.ref().child(fileName);
    final Uint8List bytes = await file.readAsBytes();
    final metadata = SettableMetadata(contentType: file.mimeType ?? 'image/jpeg');

    final uploadTask = await storageRef.putData(bytes, metadata);
    return await uploadTask.ref.getDownloadURL();
  }

  List<String> _generateSearchIndex(String title) {
    List<String> words = title.toLowerCase().split(RegExp(r'\s+'));
    return words.where((w) => w.isNotEmpty).toSet().toList();
  }

  Future<bool> saveCourse() async {
    if (!formKey.currentState!.validate()) return false;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      String? finalThumbnailUrl = existingThumbnailUrl;
      if (selectedImageFile.value != null) {
        finalThumbnailUrl = await _uploadImageToStorage(selectedImageFile.value!);
      }

      final double price = double.tryParse(priceCtrl.text) ?? 0.0;
      final statusString = isPublished.value ? 'published' : 'draft';

      if (editingCourse != null && editingCourse!.id != null) {
        // UPDATE (Jangan sentuh collection section & lesson)
        final updateData = {
          'title': titleCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'instructor_name': instructorCtrl.text.trim(),
          'price': price,
          'is_free': isFree.value,
          'estimated_duration': estimatedDurationCtrl.text.trim(),
          'level': selectedLevel.value,
          'category': selectedCategory.value,
          'status': statusString,
          'search_index': _generateSearchIndex(titleCtrl.text),
          'updated_at': FieldValue.serverTimestamp(),
        };

        if (finalThumbnailUrl != null) updateData['thumbnail'] = finalThumbnailUrl;

        await dbRefs.courseRef.doc(editingCourse!.id).update(updateData);
        successMessage.value = "Course metadata updated successfully!";
      } else {
        // CREATE BARU
        final newCourse = PublicCourseModel(
          title: titleCtrl.text.trim(),
          description: descCtrl.text.trim(),
          instructorName: instructorCtrl.text.trim(),
          price: price,
          isFree: isFree.value,
          estimatedDuration: estimatedDurationCtrl.text.trim(),
          level: selectedLevel.value,
          category: selectedCategory.value,
          thumbnail: finalThumbnailUrl,
          status: statusString,
          searchIndex: _generateSearchIndex(titleCtrl.text),
        );

        await dbRefs.courseRef.add(newCourse.toFirestore(exceptNull: true));
        successMessage.value = "New course published successfully!";
      }
      return true;
    } catch (e) {
      errorMessage.value = "An error occurred while saving.";
      debugPrint("Error saving course: $e");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
