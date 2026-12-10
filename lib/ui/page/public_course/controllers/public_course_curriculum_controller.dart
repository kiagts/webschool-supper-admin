import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../model/marketplace/course/public_course_lesson_model.dart';
import '../../../../model/marketplace/course/public_course_section_model.dart';
import '../../../../reference/firebase_reference.dart';

class PublicCourseCurriculumController extends GetxController {
  final String courseId;
  final dbRefs = Get.find<FirestoreReferences>();

  RxList<PublicCourseSectionModel> sections = <PublicCourseSectionModel>[].obs;
  RxList<PublicCourseLessonModel> allLessons = <PublicCourseLessonModel>[].obs;

  RxBool isLoading = false.obs;
  RxBool isSaving = false.obs;

  RxString successMessage = ''.obs;
  RxString errorMessage = ''.obs;

  PublicCourseCurriculumController({required this.courseId});

  @override
  void onInit() {
    super.onInit();
    _loadCurriculum();
  }

  Future<void> _loadCurriculum() async {
    isLoading.value = true;
    try {
      final sectionSnap = await dbRefs.courseSectionRef(courseId).get();
      final fetchedSections = sectionSnap.docs.map((d) => PublicCourseSectionModel.fromMap(d.data() as Map<String, dynamic>)).toList();
      fetchedSections.sort((a, b) => a.sectionNumber.compareTo(b.sectionNumber));

      final lessonSnap = await dbRefs.courseLessonRef(courseId).get();
      final fetchedLessons = lessonSnap.docs.map((d) => PublicCourseLessonModel.fromMap(d.data() as Map<String, dynamic>)).toList();
      fetchedLessons.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));

      for (var s in fetchedSections) {
        s.lessons.clear();
        s.lessons.addAll(fetchedLessons.where((l) => l.sectionId == s.id));
      }

      sections.assignAll(fetchedSections);
      allLessons.assignAll(fetchedLessons);
    } catch (e) {
      errorMessage.value = "Failed to load curriculum.";
      debugPrint("Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void addSection(String title) {
    final newId = 'section_${DateTime.now().millisecondsSinceEpoch}';
    final newSection = PublicCourseSectionModel(
      id: newId,
      sectionNumber: sections.length + 1,
      title: title,
      lessons: [],
    );
    sections.add(newSection);
  }

  void deleteSection(String sectionId) {
    sections.removeWhere((s) => s.id == sectionId);
    allLessons.removeWhere((l) => l.sectionId == sectionId);
    _reorderSections();
  }

  void _reorderSections() {
    for (int i = 0; i < sections.length; i++) {
      final old = sections[i];
      sections[i] = PublicCourseSectionModel(id: old.id, sectionNumber: i + 1, title: old.title, description: old.description, lessons: old.lessons);
    }
    sections.refresh();
  }

  // 🔹 METODE BARU: Menangani kembalian data dari Lesson Form Screen
  void addOrUpdateLessonToMemory(PublicCourseLessonModel updatedLesson) {
    final existingIndex = allLessons.indexWhere((l) => l.id == updatedLesson.id);

    if (existingIndex != -1) {
      allLessons[existingIndex] = updatedLesson; // Update jika sudah ada
    } else {
      allLessons.add(updatedLesson); // Insert jika baru
    }

    // Refresh UI memory di Section bersangkutan
    final sectionIndex = sections.indexWhere((s) => s.id == updatedLesson.sectionId);
    if (sectionIndex != -1) {
      final sectionLessons = allLessons.where((l) => l.sectionId == updatedLesson.sectionId).toList();
      sectionLessons.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber)); // Pastikan tetap urut

      sections[sectionIndex] = PublicCourseSectionModel(id: sections[sectionIndex].id, sectionNumber: sections[sectionIndex].sectionNumber, title: sections[sectionIndex].title, lessons: sectionLessons);
      sections.refresh();
    }
  }

  void deleteLesson(String sectionId, String lessonId) {
    allLessons.removeWhere((l) => l.id == lessonId);

    final sectionIndex = sections.indexWhere((s) => s.id == sectionId);
    if (sectionIndex == -1) return;

    final updatedLessons = List<PublicCourseLessonModel>.from(sections[sectionIndex].lessons)..removeWhere((l) => l.id == lessonId);

    for (int i = 0; i < updatedLessons.length; i++) {
      final old = updatedLessons[i];
      updatedLessons[i] = PublicCourseLessonModel(
        id: old.id,
        sectionId: old.sectionId,
        lessonNumber: i + 1,
        title: old.title,
        type: old.type,
        durationInSeconds: old.durationInSeconds,
        documentUrl: old.documentUrl,
        documentName: old.documentName,
        videoUrl: old.videoUrl,
        textContent: old.textContent,
        quizPassingGrade: old.quizPassingGrade,
        quizNumberOfAttempt: old.quizNumberOfAttempt,
        quizQuestionIds: old.quizQuestionIds,
        quizQuestionCount: old.quizQuestionCount,
        isFreePreview: old.isFreePreview,
      );
    }

    sections[sectionIndex] = PublicCourseSectionModel(id: sections[sectionIndex].id, sectionNumber: sections[sectionIndex].sectionNumber, title: sections[sectionIndex].title, lessons: updatedLessons);
    sections.refresh();
  }

  Future<bool> saveCurriculum() async {
    isSaving.value = true;
    try {
      final batch = FirebaseFirestore.instance.batch();

      final existingSecs = await dbRefs.courseSectionRef(courseId).get();
      for (var doc in existingSecs.docs) {
        batch.delete(doc.reference);
      }

      final existingLess = await dbRefs.courseLessonRef(courseId).get();
      for (var doc in existingLess.docs) {
        batch.delete(doc.reference);
      }

      for (var s in sections) {
        final sMap = s.toMap();
        sMap.remove('lessons');
        final sRef = dbRefs.courseSectionRef(courseId).doc(s.id);
        batch.set(sRef, sMap);
      }

      for (var s in sections) {
        for (var l in s.lessons) {
          final lRef = dbRefs.courseLessonRef(courseId).doc(l.id);
          batch.set(lRef, l.toMap());
        }
      }

      await dbRefs.courseRef.doc(courseId).update({
        'total_modules': sections.length,
        'updated_at': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      successMessage.value = "Curriculum synchronized successfully!";
      return true;
    } catch (e) {
      errorMessage.value = "Failed to sync curriculum.";
      debugPrint("Batch save error: $e");
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
