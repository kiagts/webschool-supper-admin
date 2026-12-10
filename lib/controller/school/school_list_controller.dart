// school_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/firebase_service.dart';

class SchoolListController extends GetxController {
  final BuildContext context;
  SchoolListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final items = <SchoolModel>[].obs;
  final agencies = <String, AgencyModel>{}.obs;

  // Search & Filter
  final searchQuery = ''.obs;
  final selectedAgencyId = RxnString();

  // Statistics
  final totalSchools = 0.obs;
  final activeSchools = 0.obs;
  final totalAgencies = 0.obs;
  final newThisMonth = 0.obs;

  // List Agency untuk fallback BottomSheet
  final filterAgencies = <AgencyModel>[].obs;
  final isLoadingAgencies = false.obs;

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
        dbRefs.schoolRef.count().get(),
        dbRefs.schoolRef.where('status', isEqualTo: 'active').count().get(),
        dbRefs.agencyRef.count().get(),
        dbRefs.schoolRef.where('created_at', isGreaterThanOrEqualTo: monthStart).count().get(),
      ]);
      totalSchools.value = results[0].count ?? 0;
      activeSchools.value = results[1].count ?? 0;
      totalAgencies.value = results[2].count ?? 0;
      newThisMonth.value = results[3].count ?? 0;
    } catch (e) {
      debugPrint('Error fetching school statistics: $e');
    }
  }

  Future<void> nextPage() async {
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
      Query query = dbRefs.schoolRef;

      if (selectedAgencyId.value != null) {
        query = query.where('agency_id', isEqualTo: selectedAgencyId.value);
      }

      if (searchQuery.value.isNotEmpty) {
        final lower = searchQuery.value.toLowerCase().trim();
        query = query.where('search_index', arrayContains: lower);
      }

      query = query.orderBy('created_at', descending: true).limit(pageSize);

      if (_lastDocument != null && !isRefresh) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      final List<SchoolModel> newItems = snapshot.docs.map((doc) => SchoolModel.fromFirestore(doc)).toList();

      if (isRefresh) {
        items.assignAll(newItems);
      } else {
        items.addAll(newItems);
      }

      _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      hasMorePages.value = newItems.length == pageSize;

      final agencyIds = newItems.where((e) => e.agencyId != null).map((e) => e.agencyId!).toSet().toList();
      await _fetchAgencies(agencyIds);
    } catch (e) {
      debugPrint('Error loading schools: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> loadFilterAgencies() async {
    if (filterAgencies.isNotEmpty) return;
    isLoadingAgencies.value = true;
    try {
      final snap = await dbRefs.agencyRef.orderBy('name').get();
      filterAgencies.assignAll(snap.docs.map((doc) => AgencyModel.fromFirestore(doc)));
    } catch (e) {
      debugPrint('Error loading filter agencies: $e');
    } finally {
      isLoadingAgencies.value = false;
    }
  }

  void setAgencyFilter(String? agencyId) {
    if (selectedAgencyId.value == agencyId) return;
    selectedAgencyId.value = agencyId;
    _lastDocument = null;
    _fetchPage(isRefresh: true);
  }

  Future<void> _fetchAgencies(List<String> agencyIds) async {
    final newIds = agencyIds.where((id) => !agencies.containsKey(id)).toList();
    if (newIds.isEmpty) return;

    final fetched = await FirebaseService.getItemsByListId<AgencyModel>(
      collectionRef: dbRefs.agencyRef,
      listIds: newIds,
      fromFirestore: (doc) => AgencyModel.fromFirestore(doc),
    );

    for (var agency in fetched) {
      if (agency.id != null) agencies[agency.id!] = agency;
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

  Future<bool> deleteData({required SchoolModel data, required BuildContext context}) async {
    if (data.id == null) return false;
    try {
      await dbRefs.schoolRef.doc(data.id).delete();
      items.remove(data);
      if (totalSchools.value > 0) totalSchools.value--;
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      return false;
    }
  }

  String agencyNameFor(SchoolModel school) {
    final agency = agencies[school.agencyId ?? ''];
    return agency?.name ?? AppHelper.translate('unknown');
  }
}
