import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/helper/api_helper.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/course/public_course_lesson_model.dart';

class PublicCourseLessonFormController extends GetxController {
  final PublicCourseLessonModel? editingLesson;
  final String sectionId;
  final int newLessonNumber;

  PublicCourseLessonFormController({
    this.editingLesson,
    required this.sectionId,
    required this.newLessonNumber,
  });

  final formKey = GlobalKey<FormState>();

  // --- General Information ---
  final titleCtrl = TextEditingController();
  final durationCtrl = TextEditingController();
  Rx<PublicLessonType> selectedType = PublicLessonType.video.obs;
  RxBool isFreePreview = false.obs;

  // --- Video Specific ---
  final videoUrlCtrl = TextEditingController();
  final validVideoUrl = RxnString();
  final isVideoValid = RxnBool();
  final validatingVideo = RxBool(false);

  // --- Reading / Document Specific ---
  final RxBool upLoading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxnString lessonDocumentUrl = RxnString();
  final RxnString lessonDocumentName = RxnString();
  final RxnInt lessonDocumentSize = RxnInt();

  // --- Quiz Specific ---
  final quizPassingGradeCtrl = TextEditingController();
  final quizAttemptsCtrl = TextEditingController();
  final RxList<String> quizQuestionIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();

    // Invalidate status video jika URL diketik ulang[cite: 26]
    videoUrlCtrl.addListener(() {
      final currentUrl = videoUrlCtrl.text.trim();
      if (validVideoUrl.value != null && currentUrl != validVideoUrl.value) {
        isVideoValid.value = false;
        validVideoUrl.value = null;
      }
    });

    if (editingLesson != null) {
      titleCtrl.text = editingLesson!.title;
      durationCtrl.text = editingLesson!.durationInSeconds?.toString() ?? '';
      selectedType.value = editingLesson!.type;
      isFreePreview.value = editingLesson!.isFreePreview;

      // Set Video existing data[cite: 26]
      videoUrlCtrl.text = editingLesson!.videoUrl ?? '';
      if (editingLesson!.videoUrl != null && editingLesson!.videoUrl!.isNotEmpty) {
        validVideoUrl.value = editingLesson!.videoUrl;
        isVideoValid.value = true;
      }

      // Set Document existing data
      lessonDocumentUrl.value = editingLesson!.documentUrl;
      lessonDocumentName.value = editingLesson!.documentName;
      lessonDocumentSize.value = editingLesson!.documentSize;

      // Set Quiz existing data
      quizPassingGradeCtrl.text = editingLesson!.quizPassingGrade?.toString() ?? '';
      quizAttemptsCtrl.text = editingLesson!.quizNumberOfAttempt?.toString() ?? '';
      if (editingLesson!.quizQuestionIds != null) {
        quizQuestionIds.assignAll(editingLesson!.quizQuestionIds!);
      }
    }
  }

  @override
  void onClose() {
    videoUrlCtrl.dispose();
    titleCtrl.dispose();
    durationCtrl.dispose();
    super.onClose();
  }

  // --- FUNGSI VALIDASI VIDEO YOUTUBE[cite: 26] ---
  Future<void> validateVideoUrl(BuildContext context) async {
    final url = videoUrlCtrl.text.trim();
    if (url.isEmpty) {
      NotificationWidget(title: 'Error', description: 'Please enter a valid YouTube URL').error(context);
      return;
    }

    validatingVideo.value = true;
    try {
      // Panggil API helper Anda untuk mendapatkan durasi/validasi
      String? durationStr = await ApiHelper.getVideoDuration(videoUrl: url);

      if (durationStr == null) {
        isVideoValid.value = false;
        validVideoUrl.value = null;
        NotificationWidget(title: 'Error', description: 'Invalid YouTube URL or video not found').error(context);
      } else {
        validVideoUrl.value = url;
        isVideoValid.value = true;

        // Coba konversi durasi string HH:MM:SS ke detik (jika API helper mereturn string)
        int durationSecs = _parseDurationString(durationStr);
        if (durationSecs > 0) {
          durationCtrl.text = durationSecs.toString();
        }

        NotificationWidget(title: 'Success', description: 'Video validated successfully').success(context);
      }
    } catch (e) {
      isVideoValid.value = false;
      validVideoUrl.value = null;
      NotificationWidget(title: 'Error', description: 'Error validating video URL: $e').error(context);
    } finally {
      validatingVideo.value = false;
    }
  }

  // Helper konversi format HH:MM:SS atau MM:SS ke detik
  int _parseDurationString(String durationStr) {
    try {
      List<String> parts = durationStr.split(':');
      if (parts.length == 3) {
        return (int.parse(parts[0]) * 3600) + (int.parse(parts[1]) * 60) + int.parse(parts[2]);
      } else if (parts.length == 2) {
        return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
      }
    } catch (_) {}
    return 0;
  }

  // --- FUNGSI UPLOAD FILE PDF (File Picker v12.2.0) ---
  Future<void> pickAndUploadFile(BuildContext context) async {
    try {
      upLoading.value = true;
      uploadProgress.value = 0.0;

      // 1. Menggunakan static method pickFile untuk seleksi satu file (v12.2.0)
      PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (file == null) {
        upLoading.value = false;
        return;
      }

      // 2. Properti size telah dihapus, gunakan lengthSync() (v12.2.0)
      final int fileSize = file.lengthSync() ?? 0;
      final int maxSize = 15 * 1024 * 1024; // Limit 15 MB

      if (fileSize > maxSize) {
        NotificationWidget(title: 'Error', description: 'File size exceeds 15MB limit').error(context);
        upLoading.value = false;
        return;
      }

      // 3. Parameter withData deprecated, panggil readAsBytes() secara eksplisit (v12.2.0)
      final Uint8List fileBytes = await file.readAsBytes();

      lessonDocumentName.value = file.name;
      lessonDocumentSize.value = fileSize;

      final path = 'public_courses_docs/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final ref = FirebaseStorage.instance.ref(path);

      ref
          .putData(fileBytes, SettableMetadata(contentType: 'application/pdf'))
          .snapshotEvents
          .listen(
            (TaskSnapshot snapshot) {
              uploadProgress.value = (snapshot.bytesTransferred / snapshot.totalBytes * 100).clamp(0, 100);
            },
            onError: (e) {
              NotificationWidget(title: 'Error', description: 'Error during upload: $e').error(context);
              upLoading.value = false;
            },
            onDone: () async {
              lessonDocumentUrl.value = await ref.getDownloadURL();
              NotificationWidget(title: 'Success', description: 'PDF uploaded successfully').success(context);
              upLoading.value = false;
              uploadProgress.value = 0.0;
            },
          );
    } catch (e) {
      NotificationWidget(title: 'Error', description: 'Error picking file: $e').error(context);
      upLoading.value = false;
      uploadProgress.value = 0.0;
    }
  }

  PublicCourseLessonModel? buildLessonModel(BuildContext context) {
    if (!formKey.currentState!.validate()) return null;

    if (selectedType.value == PublicLessonType.reading && lessonDocumentUrl.value == null) {
      NotificationWidget(title: 'Error', description: 'Please upload a PDF document').error(context);
      return null;
    }

    if (selectedType.value == PublicLessonType.video && isVideoValid.value != true) {
      NotificationWidget(title: 'Error', description: 'Please provide and validate a YouTube URL').error(context);
      return null;
    }

    return PublicCourseLessonModel(
      id: editingLesson?.id ?? 'lesson_${DateTime.now().millisecondsSinceEpoch}',
      sectionId: editingLesson?.sectionId ?? sectionId,
      lessonNumber: editingLesson?.lessonNumber ?? newLessonNumber,
      title: titleCtrl.text.trim(),
      type: selectedType.value,
      isFreePreview: isFreePreview.value,
      durationInSeconds: int.tryParse(durationCtrl.text),

      // Video
      videoUrl: selectedType.value == PublicLessonType.video ? validVideoUrl.value : null,

      // Document
      documentUrl: selectedType.value == PublicLessonType.reading ? lessonDocumentUrl.value : null,
      documentName: selectedType.value == PublicLessonType.reading ? lessonDocumentName.value : null,
      documentSize: selectedType.value == PublicLessonType.reading ? lessonDocumentSize.value : null,
      textContent: editingLesson?.textContent,

      // Quiz
      quizPassingGrade: selectedType.value == PublicLessonType.quiz ? int.tryParse(quizPassingGradeCtrl.text) : null,
      quizNumberOfAttempt: selectedType.value == PublicLessonType.quiz ? int.tryParse(quizAttemptsCtrl.text) : null,
      quizQuestionIds: selectedType.value == PublicLessonType.quiz ? quizQuestionIds.toList() : null,
      quizQuestionCount: selectedType.value == PublicLessonType.quiz ? quizQuestionIds.length : null,
    );
  }
}
