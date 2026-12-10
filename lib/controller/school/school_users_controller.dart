import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/reference.dart';

class SchoolUsersController extends GetxController {
  final BuildContext context;
  final SchoolModel school;
  SchoolUsersController({required this.context, required this.school});

  final dbRefs = Get.find<FirestoreReferences>();
  final items = <UserModel>[].obs;

  // Search & Filter
  final searchQuery = ''.obs;
  final roleFilter = 'all'.obs;

  // Pagination
  final int pageSize = 20;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final firstLoading = true.obs;
  final hasMorePages = true.obs;
  DocumentSnapshot? _lastDocument;

  @override
  void onInit() {
    super.onInit();
    loadInitial();
  }

  Future<void> loadInitial() async {
    firstLoading.value = true;
    _lastDocument = null;
    await fetchPage(isRefresh: true);
    firstLoading.value = false;
  }

  Future<void> fetchPage({bool isRefresh = false}) async {
    if (isLoading.value || isLoadingMore.value) return;
    isRefresh ? isLoading.value = true : isLoadingMore.value = true;

    try {
      Query query = dbRefs.userRef.where('schoolId', isEqualTo: school.id);

      if (roleFilter.value != 'all') {
        query = query.where('role', isEqualTo: roleFilter.value);
      }

      if (searchQuery.value.isNotEmpty) {
        final lower = searchQuery.value.toLowerCase().trim();
        query = query.where('search_index', arrayContains: lower);
      }

      query = query.orderBy('name').limit(pageSize);

      if (_lastDocument != null && !isRefresh) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      final List<UserModel> newItems = snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();

      if (isRefresh) {
        items.assignAll(newItems);
      } else {
        items.addAll(newItems);
      }

      _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      hasMorePages.value = newItems.length == pageSize;
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void search(String query) {
    searchQuery.value = query.trim();
    _lastDocument = null;
    fetchPage(isRefresh: true);
  }

  void setRoleFilter(String role) {
    roleFilter.value = role;
    _lastDocument = null;
    fetchPage(isRefresh: true);
  }

  void refreshData() => loadInitial();

  void nextPage() {
    if (hasMorePages.value && !isLoadingMore.value) fetchPage();
  }
}
