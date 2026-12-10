import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/course/public_course_model.dart';

class PublicCourseListController extends GetxController {
  final BuildContext context;
  PublicCourseListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final _allItems = RxList<PublicCourseModel>([]);
  final _allDocs = RxList<DocumentSnapshot>([]);

  final searchQuery = RxString('');
  final firstLoading = RxBool(true);
  final isLoadingMore = RxBool(false);
  final hasMorePages = RxBool(true);

  final int pageSize = 30;
  int _currentPage = 0;

  late final filteredItems = RxList<PublicCourseModel>();

  @override
  void onInit() {
    super.onInit();
    getAllData();
    ever(searchQuery, (_) => _applyClientFilterAndPaginate(reset: true));
  }

  Future<void> getAllData() async {
    if (isLoadingMore.value) return;
    firstLoading.value = true;
    try {
      final snap = await dbRefs.courseRef.orderBy('created_at', descending: true).get();
      final List<PublicCourseModel> tmp = snap.docs.map((doc) => PublicCourseModel.fromFirestore(doc)).toList();
      _allDocs.assignAll(snap.docs);
      _allItems.assignAll(tmp);
      _applyClientFilterAndPaginate(reset: true);
    } catch (e) {
      debugPrint('Error loading courses: $e');
    } finally {
      firstLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    _allItems.clear();
    _allDocs.clear();
    filteredItems.clear();
    _currentPage = 0;
    hasMorePages.value = true;
    await getAllData();
  }

  void search(String query) {
    final trimmed = query.trim();
    if (searchQuery.value == trimmed) return;
    searchQuery.value = trimmed;
  }

  void _applyClientFilterAndPaginate({required bool reset}) {
    if (reset) {
      _currentPage = 0;
      filteredItems.clear();
    }

    final List<PublicCourseModel> source = _allItems;
    final List<PublicCourseModel> filtered = searchQuery.value.isEmpty ? source : source.where((course) => (course.title ?? '').toLowerCase().contains(searchQuery.value.toLowerCase())).toList();

    final start = _currentPage * pageSize;
    final end = start + pageSize;
    final pageSlice = filtered.length > start ? filtered.sublist(start, end.clamp(0, filtered.length)) : <PublicCourseModel>[];

    if (reset) {
      filteredItems.assignAll(pageSlice);
    } else {
      filteredItems.addAll(pageSlice);
    }
    hasMorePages.value = end < filtered.length;
    _currentPage++;
  }

  void clientPaginate() {
    if (isLoadingMore.value || !hasMorePages.value) return;
    isLoadingMore.value = true;
    _applyClientFilterAndPaginate(reset: false);
    isLoadingMore.value = false;
  }

  Future<void> togglePublishStatus(PublicCourseModel data, bool isPublished) async {
    final newStatus = isPublished ? 'published' : 'draft';

    try {
      await dbRefs.courseRef.doc(data.id).update({'status': newStatus});

      final updatedData = data.copyWith(status: newStatus);
      final idxAll = _allItems.indexWhere((e) => e.id == data.id);
      if (idxAll != -1) _allItems[idxAll] = updatedData;

      final idxFilter = filteredItems.indexWhere((e) => e.id == data.id);
      if (idxFilter != -1) filteredItems[idxFilter] = updatedData;
    } catch (e) {
      debugPrint('Failed to toggle status: $e');
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Gagal mengubah status course.').error(context);
      }
    }
  }

  Future<bool> deleteData({required PublicCourseModel data, required BuildContext context}) async {
    try {
      await dbRefs.courseRef.doc(data.id).delete();
      final masterIdx = _allItems.indexWhere((e) => e.id == data.id);
      if (masterIdx != -1) _allItems.removeAt(masterIdx);
      _applyClientFilterAndPaginate(reset: true);
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      return false;
    }
  }
}
