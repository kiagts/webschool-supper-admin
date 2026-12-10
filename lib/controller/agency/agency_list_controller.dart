// agency_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';

class AgencyListController extends GetxController {
  final BuildContext context;
  AgencyListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final items = <AgencyModel>[].obs;
  final searchQuery = ''.obs;

  // Statistics
  final totalAgencies = 0.obs;
  final totalSchools = 0.obs;
  final newThisMonth = 0.obs;
  final withLogoCount = 0.obs;

  // Pagination Server-Side
  final pageSize = 30;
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
    await Future.wait([
      _fetchStatistics(),
      _fetchPage(isRefresh: true),
    ]);
    firstLoading.value = false;
  }

  Future<void> _fetchStatistics() async {
    try {
      final now = DateTime.now();
      final monthStart = Timestamp.fromDate(DateTime(now.year, now.month, 1));
      final results = await Future.wait([
        dbRefs.agencyRef.count().get(),
        dbRefs.schoolRef.count().get(),
        dbRefs.agencyRef.where('created_at', isGreaterThanOrEqualTo: monthStart).count().get(),
      ]);
      totalAgencies.value = results[0].count ?? 0;
      totalSchools.value = results[1].count ?? 0;
      newThisMonth.value = results[2].count ?? 0;
    } catch (e) {
      debugPrint('Error fetching agency stats: $e');
    }
  }

  Future<void> clientPaginate() async {
    if (!hasMorePages.value || isLoadingMore.value) return;
    await _fetchPage();
  }

  Future<void> _fetchPage({bool isRefresh = false}) async {
    if (isLoading.value || isLoadingMore.value) return;

    if (isRefresh) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      Query query = dbRefs.agencyRef.orderBy('created_at', descending: true).limit(pageSize);

      if (searchQuery.value.isNotEmpty) {
        final lower = searchQuery.value.toLowerCase();
        query = dbRefs.agencyRef.where('search_index', arrayContains: lower).orderBy('created_at', descending: true).limit(pageSize);
      }

      if (_lastDocument != null && !isRefresh) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      final List<AgencyModel> newItems = snapshot.docs.map((doc) => AgencyModel.fromFirestore(doc)).toList();

      if (isRefresh) {
        items.assignAll(newItems);
      } else {
        items.addAll(newItems);
      }

      withLogoCount.value = items.where((a) => (a.image ?? '').isNotEmpty).length;
      _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      hasMorePages.value = newItems.length == pageSize;
    } catch (e) {
      debugPrint('Error loading agencies: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void search(String query) {
    if (searchQuery.value == query.trim()) return;
    searchQuery.value = query.trim();
    _lastDocument = null;
    _fetchPage(isRefresh: true);
  }

  Future<void> refreshData() async {
    await loadInitial();
  }

  Future<bool> deleteData({required AgencyModel data, required BuildContext context}) async {
    if (data.id == null) return false;

    try {
      await dbRefs.agencyRef.doc(data.id).delete();
      if ((data.image ?? '').isNotEmpty) {
        try {
          await FirebaseStorage.instance.refFromURL(data.image!).delete();
        } catch (_) {}
      }

      items.remove(data);
      if (totalAgencies.value > 0) totalAgencies.value--;
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      return false;
    }
  }
}
