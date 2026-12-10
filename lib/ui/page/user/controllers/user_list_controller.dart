// user_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/firebase_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class UserListController extends GetxController {
  final BuildContext context;
  UserListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final items = <UserModel>[].obs;
  final agencies = <String, AgencyModel>{}.obs;
  final schools = <String, SchoolModel>{}.obs;

  // Search & Filter
  final searchQuery = ''.obs;
  final selectedAgencyId = RxnString();
  final selectedSchoolId = RxnString();
  final selectedTier = RxnString();

  // Progressive Filter
  final filterAgencies = <AgencyModel>[].obs;
  final filterSchools = <SchoolModel>[].obs;
  final isLoadingFilters = false.obs;

  final isResyncing = false.obs;

  // Statistics
  final totalUsers = 0.obs;
  final totalPremium = 0.obs;
  final totalActive = 0.obs;
  final totalStudents = 0.obs;
  final totalTeachers = 0.obs;
  final totalStaff = 0.obs;
  final totalParents = 0.obs;

  // Pagination & Caching System
  final int pageSize = 30;
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final isLoadingPage = false.obs;

  // Memory Cache untuk menyimpan data yang sudah pernah di-load
  final Map<int, List<UserModel>> pageCache = {};
  // Menyimpan dokumen terakhir per halaman sebagai kursor Firestore
  final Map<int, DocumentSnapshot> pageCursors = {};

  @override
  void onInit() {
    super.onInit();
    loadInitial();

    debounce(
      searchQuery,
      (_) => goToPage(1, forceRefresh: true),
      time: const Duration(milliseconds: 500),
    );
  }

  Future<void> loadInitial() async {
    isLoadingPage.value = true;
    await _fetchStatistics();
    await goToPage(1, forceRefresh: true);
    isLoadingPage.value = false;
  }

  Future<void> _fetchStatistics() async {
    try {
      final futures = await Future.wait([
        dbRefs.userRef.count().get(),
        dbRefs.userRef.where('subscription_tier', isEqualTo: 'premium').count().get(),
        dbRefs.userRef.where('status', isEqualTo: 'active').count().get(),
        dbRefs.userRef.where('role', isEqualTo: 'student').count().get(),
        dbRefs.userRef.where('role', isEqualTo: 'teacher').count().get(),
        dbRefs.userRef.where('role', isEqualTo: 'staff').count().get(),
        dbRefs.userRef.where('role', isEqualTo: 'parent').count().get(),
      ]);

      totalUsers.value = futures[0].count ?? 0;
      totalPremium.value = futures[1].count ?? 0;
      totalActive.value = futures[2].count ?? 0;
      totalStudents.value = futures[3].count ?? 0;
      totalTeachers.value = futures[4].count ?? 0;
      totalStaff.value = futures[5].count ?? 0;
      totalParents.value = futures[6].count ?? 0;

      // Hitung total halaman berdasarkan jumlah user
      totalPages.value = (totalUsers.value / pageSize).ceil();
      if (totalPages.value == 0) totalPages.value = 1;
    } catch (e) {
      debugPrint('Error fetching stats: $e');
    }
  }

  Query _buildBaseQuery() {
    Query query = dbRefs.userRef;

    if (selectedSchoolId.value != null) {
      query = query.where('schoolId', isEqualTo: selectedSchoolId.value);
    } else if (selectedAgencyId.value != null) {
      query = query.where('agencyId', isEqualTo: selectedAgencyId.value);
    }
    if (selectedTier.value != null) {
      query = query.where('subscription_tier', isEqualTo: selectedTier.value);
    }
    if (searchQuery.value.isNotEmpty) {
      final lower = searchQuery.value.toLowerCase().trim();
      query = query.where('search_index', arrayContains: lower);
    }

    return query.orderBy('created_at', descending: true).limit(pageSize);
  }

  /// Pindah Halaman dengan Smart Caching
  Future<void> goToPage(int targetPage, {bool forceRefresh = false}) async {
    if (targetPage < 1 || (totalPages.value > 0 && targetPage > totalPages.value)) return;

    // Bersihkan cache jika filter berubah atau user me-refresh paksa
    if (forceRefresh) {
      pageCache.clear();
      pageCursors.clear();
      await _fetchStatistics();
    }
    // Ambil dari memori (RAM) jika halaman sudah pernah dikunjungi (Instant Load)
    else if (pageCache.containsKey(targetPage)) {
      currentPage.value = targetPage;
      items.assignAll(pageCache[targetPage]!);
      return;
    }

    isLoadingPage.value = true;
    try {
      // Cari kursor terdekat untuk melakukan 'jump' jika user melompati beberapa halaman
      int closestPage = targetPage - 1;
      while (closestPage > 0 && !pageCursors.containsKey(closestPage)) {
        closestPage--;
      }

      // Fetch berurutan dari kursor terdekat untuk mencapai target halaman
      for (int p = closestPage + 1; p <= targetPage; p++) {
        Query query = _buildBaseQuery();
        if (p > 1 && pageCursors.containsKey(p - 1)) {
          query = query.startAfterDocument(pageCursors[p - 1]!);
        }

        final snapshot = await query.get();

        if (snapshot.docs.isNotEmpty) {
          pageCursors[p] = snapshot.docs.last;

          if (p == targetPage) {
            List<UserModel> tempUsers = snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
            await _fetchRelationsForUsers(tempUsers);

            pageCache[p] = tempUsers;
            currentPage.value = p;
            items.assignAll(tempUsers);
          }
        } else {
          // Halaman kosong / End of data
          if (p == targetPage) {
            pageCache[p] = [];
            currentPage.value = p;
            items.clear();
          }
          break;
        }
      }
    } catch (e) {
      debugPrint('Error loading page $targetPage: $e');
    } finally {
      isLoadingPage.value = false;
    }
  }

  Future<void> _fetchRelationsForUsers(List<UserModel> users) async {
    final agencyIds = users.where((e) => e.agencyId != null).map((e) => e.agencyId!).toSet().toList();
    final schoolIds = users.where((e) => e.schoolId != null).map((e) => e.schoolId!).toSet().toList();
    await Future.wait([_fetchAgencies(agencyIds), _fetchSchools(schoolIds)]);
  }

  // --- PROGRESSIVE FILTER DATA LOADERS ---
  Future<void> loadFilterAgencies() async {
    if (filterAgencies.isNotEmpty) return;
    isLoadingFilters.value = true;
    try {
      final snap = await dbRefs.agencyRef.get();
      final fetchedAgencies = snap.docs.map((doc) => AgencyModel.fromFirestore(doc)).toList();
      fetchedAgencies.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
      filterAgencies.assignAll(fetchedAgencies);
    } catch (e) {
      debugPrint('Error agencies: $e');
    } finally {
      isLoadingFilters.value = false;
    }
  }

  Future<void> loadFilterSchoolsByAgency(String agencyId) async {
    isLoadingFilters.value = true;
    try {
      final snap = await dbRefs.schoolRef.where('agency_id', isEqualTo: agencyId).get();
      final fetchedSchools = snap.docs.map((doc) => SchoolModel.fromFirestore(doc)).toList();
      fetchedSchools.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
      filterSchools.assignAll(fetchedSchools);
    } catch (e) {
      debugPrint('Error schools: $e');
    } finally {
      isLoadingFilters.value = false;
    }
  }

  // --- FILTER & ACTIONS ---
  void applyInstitutionFilter({String? agencyId, String? schoolId}) {
    selectedAgencyId.value = agencyId;
    selectedSchoolId.value = schoolId;
    goToPage(1, forceRefresh: true);
  }

  void setTierFilter(String? tier) {
    if (selectedTier.value == tier) return;
    selectedTier.value = tier;
    goToPage(1, forceRefresh: true);
  }

  void search(String query) {
    if (searchQuery.value == query.trim()) return;
    searchQuery.value = query.trim();
  }

  Future<void> refreshData() async => await goToPage(currentPage.value, forceRefresh: true);

  // --- HELPERS FETCH RELASI ---
  Future<void> _fetchAgencies(List<String> ids) async {
    final newIds = ids.where((id) => !agencies.containsKey(id)).toList();
    if (newIds.isEmpty) return;
    final fetched = await FirebaseService.getItemsByListId<AgencyModel>(
      collectionRef: dbRefs.agencyRef,
      listIds: newIds,
      fromFirestore: (doc) => AgencyModel.fromFirestore(doc),
    );
    for (var a in fetched) {
      if (a.id != null) agencies[a.id!] = a;
    }
  }

  Future<void> _fetchSchools(List<String> ids) async {
    final newIds = ids.where((id) => !schools.containsKey(id)).toList();
    if (newIds.isEmpty) return;
    final fetched = await FirebaseService.getItemsByListId<SchoolModel>(
      collectionRef: dbRefs.schoolRef,
      listIds: newIds,
      fromFirestore: (doc) => SchoolModel.fromFirestore(doc),
    );
    for (var s in fetched) {
      if (s.id != null) schools[s.id!] = s;
    }
  }

  // --- RESYNC & TOGGLE STATUS ---
  Future<void> resynchronizeData() async {
    isResyncing.value = true;
    try {
      final snapshot = await dbRefs.userRef.get();
      final usersToUpdate = <DocumentSnapshot>[];
      final requiredSchoolIds = <String>{};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        bool needsTierSync = data['subscription_tier'] == null;
        bool needsAgencySync = data['agencyId'] == null && data['schoolId'] != null;

        if (needsTierSync || needsAgencySync) {
          usersToUpdate.add(doc);
          if (needsAgencySync) requiredSchoolIds.add(data['schoolId'] as String);
        }
      }

      if (usersToUpdate.isEmpty) {
        AppSnackbar.success(context, 'All user data is already synchronized');
        return;
      }

      final Map<String, String> schoolToAgencyMap = {};
      if (requiredSchoolIds.isNotEmpty) {
        final fetchedSchools = await FirebaseService.getItemsByListId<SchoolModel>(
          collectionRef: dbRefs.schoolRef,
          listIds: requiredSchoolIds.toList(),
          fromFirestore: (doc) => SchoolModel.fromFirestore(doc),
        );
        for (var school in fetchedSchools) {
          if (school.id != null) schoolToAgencyMap[school.id!] = school.agencyId ?? '';
        }
      }

      WriteBatch batch = FirebaseFirestore.instance.batch();
      int updatedCount = 0;
      int currentBatchCount = 0;

      for (var doc in usersToUpdate) {
        final data = doc.data() as Map<String, dynamic>;
        Map<String, dynamic> updates = {};

        if (data['subscription_tier'] == null) updates['subscription_tier'] = 'free';
        if (data['agencyId'] == null && data['schoolId'] != null) {
          final schoolId = data['schoolId'] as String;
          final agencyId = schoolToAgencyMap[schoolId];
          if (agencyId != null && agencyId.isNotEmpty) updates['agencyId'] = agencyId;
        }

        if (updates.isNotEmpty) {
          batch.update(doc.reference, updates);
          updatedCount++;
          currentBatchCount++;

          if (currentBatchCount == 500) {
            await batch.commit();
            batch = FirebaseFirestore.instance.batch();
            currentBatchCount = 0;
          }
        }
      }

      if (currentBatchCount > 0) await batch.commit();
      AppSnackbar.success(context, updatedCount > 0 ? 'Successfully resynced $updatedCount users' : 'All user data is already synchronized');
      if (updatedCount > 0) await refreshData();
    } catch (e) {
      AppSnackbar.error(context, 'Failed to resync data');
    } finally {
      isResyncing.value = false;
    }
  }

  Future<void> toggleUserStatus(UserModel user) async {
    final isCurrentlyActive = user.status == UserStatus.active;
    final newStatusString = isCurrentlyActive ? 'inactive' : 'active';
    final newStatusEnum = isCurrentlyActive ? UserStatus.inactive : UserStatus.active;

    try {
      await dbRefs.userRef.doc(user.id).update({'status': newStatusString});
      final index = items.indexWhere((e) => e.id == user.id);
      if (index != -1) {
        items[index] = items[index].copyWith(status: newStatusEnum);
        // Perbarui data di cache agar tidak hilang saat navigasi halaman
        if (pageCache.containsKey(currentPage.value)) {
          pageCache[currentPage.value]![index] = items[index];
        }
        items.refresh();
      }
      AppSnackbar.success(context, '${user.name ?? 'User'} has been ${isCurrentlyActive ? 'deactivated' : 'activated'}');
    } catch (e) {
      AppSnackbar.error(context, 'Failed to update user status');
    }
  }

  String agencyNameFor(UserModel user) => agencies[user.agencyId ?? '']?.name ?? '-';
  String schoolNameFor(UserModel user) => schools[user.schoolId ?? '']?.name ?? '-';

  int get totalInactive => (totalUsers.value - totalActive.value).clamp(0, totalUsers.value);
  double get activeRatePercent => totalUsers.value == 0 ? 0.0 : (totalActive.value / totalUsers.value) * 100.0;
}
