// user_subscription_report_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/firebase_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

enum UserSubFilterStatus { active, expiringSoon, needsSync, expired }

class SubTrendPoint {
  final String label;
  final int totalCount;
  final int activeCount;
  SubTrendPoint(this.label, this.totalCount, this.activeCount);
}

class SubMetricPoint {
  final String label;
  final double value;
  SubMetricPoint(this.label, this.value);
}

class UserSubscriptionReportController extends GetxController {
  final BuildContext context;
  UserSubscriptionReportController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  // Items (langsung dari koleksi users) & Hydrated Relations
  final items = <UserModel>[].obs;
  final schoolsMap = <String, SchoolModel>{}.obs;
  final agenciesMap = <String, AgencyModel>{}.obs;

  // Filters & UI toggles
  final searchQuery = ''.obs;
  final selectedAgencyId = RxnString();
  final selectedSchoolId = RxnString();
  final selectedStatus = Rxn<UserSubFilterStatus>();
  final selectedTier = RxnString();
  final showCharts = true.obs;
  final rightChartTab = 0.obs; // 0 = Tier Donut, 1 = Top Schools

  // Executive KPIs
  final totalSubscriptions = 0.obs;
  final totalActive = 0.obs;
  final totalExpiringSoon = 0.obs; // <= 7 hari
  final totalNeedsResync = 0.obs; // tier != free tapi tanggal sudah lewat
  final totalExpired = 0.obs;
  final activeRatePercent = 0.0.obs;

  // Interactive Chart Datasets
  final trendSeries = <SubTrendPoint>[].obs;
  final tierDistribution = <SubMetricPoint>[].obs;
  final topSchoolsSeries = <SubMetricPoint>[].obs;

  // Pagination & Action States
  final int pageSize = 25;
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final totalFilteredCount = 0.obs;
  final isLoadingPage = false.obs;
  final isProcessingAction = false.obs;
  final isResyncing = false.obs;
  final resyncProgressText = ''.obs;

  List<UserModel> _allSubscribedUsersCache = [];

  @override
  void onInit() {
    super.onInit();
    loadInitial();
    debounce(
      searchQuery,
      (_) => _applyLocalFiltersAndPaginate(1),
      time: const Duration(milliseconds: 350),
    );
  }

  Future<void> loadInitial() async {
    await fetchSubscriptions(resetPage: true);
  }

  // =========================================================================
  // STATUS HELPERS BERBASIS USER MODEL
  // =========================================================================
  bool isPaidTier(UserModel u) => u.subscriptionTier.trim().isNotEmpty && u.subscriptionTier.toLowerCase() != 'free';

  bool isPeriodEnded(UserModel u, [DateTime? now]) {
    final end = u.subscriptionEndDate;
    if (end == null) return false;
    return end.toDate().isBefore(now ?? DateTime.now());
  }

  bool isEffectivelyActive(UserModel u, [DateTime? now]) {
    return isPaidTier(u) && !isPeriodEnded(u, now);
  }

  bool needsResync(UserModel u, [DateTime? now]) {
    return isPaidTier(u) && isPeriodEnded(u, now);
  }

  bool isExpiringSoon(UserModel u, [DateTime? now]) {
    if (!isEffectivelyActive(u, now)) return false;
    final end = u.subscriptionEndDate;
    if (end == null) return false;
    final days = end.toDate().difference(now ?? DateTime.now()).inDays;
    return days >= 0 && days <= 7;
  }

  UserSubFilterStatus effectiveStatusOf(UserModel u, [DateTime? now]) {
    final t = now ?? DateTime.now();
    if (needsResync(u, t)) return UserSubFilterStatus.needsSync;
    if (isExpiringSoon(u, t)) return UserSubFilterStatus.expiringSoon;
    if (isEffectivelyActive(u, t)) return UserSubFilterStatus.active;
    return UserSubFilterStatus.expired;
  }

  // =========================================================================
  // FETCH LANGSUNG DARI KOLEKSI USERS
  // =========================================================================
  Future<void> fetchSubscriptions({bool resetPage = true}) async {
    isLoadingPage.value = true;
    try {
      final Map<String, UserModel> merged = {};

      if (selectedSchoolId.value != null) {
        final snap = await dbRefs.userRef.where('schoolId', isEqualTo: selectedSchoolId.value).get();
        for (final doc in snap.docs) {
          final u = UserModel.fromFirestore(doc);
          if (_hasSubscriptionRecord(u) && u.id != null) merged[u.id!] = u;
        }
      } else if (selectedAgencyId.value != null) {
        final snap = await dbRefs.userRef.where('agencyId', isEqualTo: selectedAgencyId.value).get();
        for (final doc in snap.docs) {
          final u = UserModel.fromFirestore(doc);
          if (_hasSubscriptionRecord(u) && u.id != null) merged[u.id!] = u;
        }
      } else {
        // Dua query single-field paralel (tanpa perlu composite index):
        // 1) User dengan tier selain 'free' (termasuk yang belum resync)
        // 2) User yang memiliki subscription_end_date (termasuk yang sudah expired/free)
        final results = await Future.wait([
          dbRefs.userRef.where('subscription_tier', isNotEqualTo: 'free').get(),
          dbRefs.userRef.where('subscription_end_date', isNull: false).get(),
        ]);

        for (final snap in results) {
          for (final doc in snap.docs) {
            final u = UserModel.fromFirestore(doc);
            if (u.id != null) merged[u.id!] = u;
          }
        }
      }

      final fetched = merged.values.toList();
      // Urutkan berdasarkan masa berakhir terbaru (atau createdAt jika null)
      fetched.sort((a, b) {
        final aTime = a.subscriptionEndDate ?? a.subscriptionDetails?.startDate ?? a.createdAt;
        final bTime = b.subscriptionEndDate ?? b.subscriptionDetails?.startDate ?? b.createdAt;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      await _hydrateRelations(fetched);

      _allSubscribedUsersCache = fetched;
      _recalculateStatsAndCharts(fetched);
      _applyLocalFiltersAndPaginate(resetPage ? 1 : currentPage.value);
    } catch (e) {
      debugPrint('Error fetching user subscriptions from users: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Gagal memuat laporan subscription: $e');
      }
    } finally {
      isLoadingPage.value = false;
    }
  }

  bool _hasSubscriptionRecord(UserModel u) {
    return isPaidTier(u) || u.subscriptionEndDate != null || u.subscriptionDetails != null;
  }

  void _recalculateStatsAndCharts(List<UserModel> list) {
    final now = DateTime.now();
    totalSubscriptions.value = list.length;

    int active = 0;
    int expiringSoon = 0;
    int needSync = 0;
    int expired = 0;

    final Map<String, int> tierCounts = {};
    final Map<String, int> schoolCounts = {};

    // 6-month trend buckets
    final monthFmt = DateFormat('MMM yy');
    final Map<String, int> monthTotal = {};
    final Map<String, int> monthActive = {};
    for (int i = 5; i >= 0; i--) {
      final dt = DateTime(now.year, now.month - i, 1);
      final k = monthFmt.format(dt);
      monthTotal[k] = 0;
      monthActive[k] = 0;
    }

    for (final user in list) {
      final effActive = isEffectivelyActive(user, now);
      if (effActive) {
        active++;
        if (isExpiringSoon(user, now)) expiringSoon++;
      } else if (needsResync(user, now)) {
        needSync++;
        expired++;
      } else {
        expired++;
      }

      final tierKey = user.subscriptionTier.trim().isEmpty ? 'FREE' : user.subscriptionTier.toUpperCase();
      tierCounts[tierKey] = (tierCounts[tierKey] ?? 0) + 1;

      final schoolName = schoolFor(user)?.name ?? 'Global / Personal';
      schoolCounts[schoolName] = (schoolCounts[schoolName] ?? 0) + 1;

      final refTs = user.subscriptionDetails?.startDate ?? user.createdAt ?? user.subscriptionEndDate;
      if (refTs != null) {
        final mk = monthFmt.format(refTs.toDate());
        if (monthTotal.containsKey(mk)) {
          monthTotal[mk] = (monthTotal[mk] ?? 0) + 1;
          if (effActive) {
            monthActive[mk] = (monthActive[mk] ?? 0) + 1;
          }
        }
      }
    }

    totalActive.value = active;
    totalExpiringSoon.value = expiringSoon;
    totalNeedsResync.value = needSync;
    totalExpired.value = expired;
    activeRatePercent.value = list.isEmpty ? 0.0 : (active / list.length) * 100.0;

    trendSeries.assignAll(
      monthTotal.keys.map((k) => SubTrendPoint(k, monthTotal[k] ?? 0, monthActive[k] ?? 0)).toList(),
    );

    final sortedTiers = tierCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    tierDistribution.assignAll(sortedTiers.map((e) => SubMetricPoint(e.key, e.value.toDouble())).toList());

    final sortedSchools = schoolCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    topSchoolsSeries.assignAll(
      sortedSchools.take(5).map((e) => SubMetricPoint(e.key, e.value.toDouble())).toList(),
    );
  }

  void _applyLocalFiltersAndPaginate(int targetPage) {
    final now = DateTime.now();
    final q = searchQuery.value.toLowerCase().trim();
    final st = selectedStatus.value;
    final tier = selectedTier.value?.toLowerCase();

    final filtered = _allSubscribedUsersCache.where((user) {
      if (st != null) {
        if (st == UserSubFilterStatus.active && !isEffectivelyActive(user, now)) return false;
        if (st == UserSubFilterStatus.expiringSoon && !isExpiringSoon(user, now)) return false;
        if (st == UserSubFilterStatus.needsSync && !needsResync(user, now)) return false;
        if (st == UserSubFilterStatus.expired && isEffectivelyActive(user, now)) return false;
      }

      if (tier != null && tier.isNotEmpty && user.subscriptionTier.toLowerCase() != tier) {
        return false;
      }

      if (q.isEmpty) return true;
      final school = schoolFor(user);
      final agency = agencyFor(user);
      return (user.name?.toLowerCase().contains(q) ?? false) ||
          (user.email?.toLowerCase().contains(q) ?? false) ||
          (user.phone?.toLowerCase().contains(q) ?? false) ||
          user.subscriptionTier.toLowerCase().contains(q) ||
          (user.subscriptionDetails?.packageName.toLowerCase().contains(q) ?? false) ||
          (school?.name?.toLowerCase().contains(q) ?? false) ||
          (agency?.name?.toLowerCase().contains(q) ?? false);
    }).toList();

    totalFilteredCount.value = filtered.length;
    final int calcPages = (filtered.length / pageSize).ceil();
    totalPages.value = calcPages == 0 ? 1 : calcPages;
    final int safePage = targetPage.clamp(1, totalPages.value);
    currentPage.value = safePage;

    final int start = (safePage - 1) * pageSize;
    final int end = (start + pageSize).clamp(0, filtered.length);
    items.assignAll(start < filtered.length ? filtered.sublist(start, end) : []);
  }

  void goToPage(int page) {
    if (page < 1 || page > totalPages.value) return;
    _applyLocalFiltersAndPaginate(page);
  }

  Future<void> _hydrateRelations(List<UserModel> users) async {
    final schoolIds = <String>{};
    for (final u in users) {
      final sid = u.schoolId;
      if (sid != null && sid.isNotEmpty && !schoolsMap.containsKey(sid)) {
        schoolIds.add(sid);
      }
    }
    if (schoolIds.isNotEmpty) {
      final fetchedSchools = await FirebaseService.getItemsByListId<SchoolModel>(
        collectionRef: dbRefs.schoolRef,
        listIds: schoolIds.toList(),
        fromFirestore: (doc) => SchoolModel.fromFirestore(doc),
      );
      for (final sc in fetchedSchools) {
        if (sc.id != null) schoolsMap[sc.id!] = sc;
      }
    }

    final agencyIds = <String>{};
    for (final u in users) {
      final school = schoolsMap[u.schoolId ?? ''];
      final aid = school?.agencyId ?? u.agencyId;
      if (aid != null && aid.isNotEmpty && !agenciesMap.containsKey(aid)) {
        agencyIds.add(aid);
      }
    }
    if (agencyIds.isNotEmpty) {
      final fetchedAgencies = await FirebaseService.getItemsByListId<AgencyModel>(
        collectionRef: dbRefs.agencyRef,
        listIds: agencyIds.toList(),
        fromFirestore: (doc) => AgencyModel.fromFirestore(doc),
      );
      for (final ag in fetchedAgencies) {
        if (ag.id != null) agenciesMap[ag.id!] = ag;
      }
    }
  }

  void applyInstitutionFilter({String? agencyId, String? schoolId}) {
    selectedAgencyId.value = agencyId;
    selectedSchoolId.value = schoolId;
    fetchSubscriptions(resetPage: true);
  }

  void setStatusFilter(UserSubFilterStatus? status) {
    selectedStatus.value = status;
    _applyLocalFiltersAndPaginate(1);
  }

  void setTierFilter(String? tier) {
    selectedTier.value = tier;
    _applyLocalFiltersAndPaginate(1);
  }

  void search(String query) {
    if (searchQuery.value == query.trim()) return;
    searchQuery.value = query.trim();
  }

  void clearAllFilters() {
    final bool needRefetch = selectedAgencyId.value != null || selectedSchoolId.value != null;
    selectedAgencyId.value = null;
    selectedSchoolId.value = null;
    selectedStatus.value = null;
    selectedTier.value = null;
    searchQuery.value = '';
    if (needRefetch) {
      fetchSubscriptions(resetPage: true);
    } else {
      _applyLocalFiltersAndPaginate(1);
    }
  }

  // =========================================================================
  // AKSI SUPER ADMIN (PERPANJANG & NONAKTIFKAN)
  // =========================================================================
  Future<void> extendSubscription(UserModel user, int extraDays, {String? tier, String? note}) async {
    if (user.id == null || user.id!.isEmpty) return;
    isProcessingAction.value = true;
    try {
      final now = DateTime.now();
      final currentEnd = user.subscriptionEndDate?.toDate();
      final baseEnd = (currentEnd != null && currentEnd.isAfter(now)) ? currentEnd : now;
      final newEnd = baseEnd.add(Duration(days: extraDays));
      final newEndTs = Timestamp.fromDate(newEnd);
      final nowTs = Timestamp.now();

      final targetTier = (tier != null && tier.isNotEmpty) ? tier : (isPaidTier(user) ? user.subscriptionTier : 'premium');

      final batch = FirebaseFirestore.instance.batch();
      batch.set(
        dbRefs.userRef.doc(user.id!),
        {
          'subscription_tier': targetTier,
          'subscription_end_date': newEndTs,
          'subscription_details': {
            'package_id': user.subscriptionDetails?.packageId ?? 'admin_manual',
            'package_name': user.subscriptionDetails?.packageName ?? 'Premium (${targetTier.toUpperCase()})',
            'start_date': user.subscriptionDetails?.startDate ?? nowTs,
          },
        },
        SetOptions(merge: true),
      );

      // Sinkronkan juga dokumen globalUserSubscriptions jika user memiliki activeSubscriptionId
      if (user.activeSubscriptionId != null && user.activeSubscriptionId!.isNotEmpty) {
        final subRef = dbRefs.globalUserSubscriptionsRef.doc(user.activeSubscriptionId!);
        final subSnap = await subRef.get();
        if (subSnap.exists) {
          batch.update(subRef, {
            'status': 'active',
            'tier': targetTier,
            'current_period_end': newEndTs,
            'granted_by': 'admin_manual',
            if (note != null && note.isNotEmpty) 'notes': note,
            'updated_at': nowTs,
          });
        }
      }

      await batch.commit();
      if (context.mounted) {
        AppSnackbar.success(context, 'Langganan ${user.name ?? 'user'} diperpanjang $extraDays hari hingga ${DateFormat('dd MMM yyyy').format(newEnd)}');
      }
      await fetchSubscriptions(resetPage: false);
    } catch (e) {
      debugPrint('Error extending user subscription: $e');
      if (context.mounted) AppSnackbar.error(context, 'Gagal memperpanjang langganan: $e');
    } finally {
      isProcessingAction.value = false;
    }
  }

  Future<void> revokeSubscription(UserModel user, {String? note}) async {
    if (user.id == null || user.id!.isEmpty) return;
    isProcessingAction.value = true;
    try {
      final nowTs = Timestamp.now();
      final batch = FirebaseFirestore.instance.batch();

      batch.set(
        dbRefs.userRef.doc(user.id!),
        {
          'subscription_tier': 'free',
          'subscription_end_date': nowTs,
        },
        SetOptions(merge: true),
      );

      if (user.activeSubscriptionId != null && user.activeSubscriptionId!.isNotEmpty) {
        final subRef = dbRefs.globalUserSubscriptionsRef.doc(user.activeSubscriptionId!);
        final subSnap = await subRef.get();
        if (subSnap.exists) {
          batch.update(subRef, {
            'status': 'canceled',
            'cancel_at_period_end': true,
            if (note != null && note.isNotEmpty) 'notes': note,
            'updated_at': nowTs,
          });
        }
      }

      await batch.commit();
      if (context.mounted) {
        AppSnackbar.success(context, 'Langganan ${user.name ?? 'user'} berhasil diturunkan ke Free');
      }
      await fetchSubscriptions(resetPage: false);
    } catch (e) {
      debugPrint('Error revoking user subscription: $e');
      if (context.mounted) AppSnackbar.error(context, 'Gagal menonaktifkan langganan: $e');
    } finally {
      isProcessingAction.value = false;
    }
  }

  // =========================================================================
  // RESINKRONISASI MASSAL EXPIRED (CHUNKED TRANSACTION + BULK COMMIT)
  // =========================================================================
  /// Memindai seluruh user dengan tier non-free yang tanggal `subscription_end_date`-nya
  /// sudah lewat, lalu menurunkannya ke `'free'` secara atomik per-chunk via Firestore Transaction.
  Future<void> resyncExpiredSubscriptions() async {
    if (isResyncing.value) return;
    isResyncing.value = true;
    resyncProgressText.value = 'Memindai akun kedaluwarsa...';

    try {
      final now = DateTime.now();
      final nowTs = Timestamp.now();

      final snap = await dbRefs.userRef.where('subscription_tier', isNotEqualTo: 'free').get();
      final candidates = snap.docs.map((d) => UserModel.fromFirestore(d)).where((u) => u.id != null && u.subscriptionEndDate != null && u.subscriptionEndDate!.toDate().isBefore(now)).toList();

      if (candidates.isEmpty) {
        if (context.mounted) {
          AppSnackbar.success(context, 'Semua akun sudah sinkron. Tidak ada tier aktif yang kedaluwarsa.');
        }
        return;
      }

      int downgradedCount = 0;
      int expiredSubDocs = 0;
      const int chunkSize = 15; // Aman di bawah batas operasi transaksi Firestore

      for (int i = 0; i < candidates.length; i += chunkSize) {
        final end = (i + chunkSize > candidates.length) ? candidates.length : i + chunkSize;
        final chunk = candidates.sublist(i, end);
        resyncProgressText.value = 'Menyinkronkan $end / ${candidates.length}...';

        await FirebaseFirestore.instance.runTransaction((transaction) async {
          // 1. Tahap READ (wajib sebelum WRITE di Firestore Transaction)
          final userRefs = chunk.map((u) => dbRefs.userRef.doc(u.id!)).toList();
          final userSnaps = <DocumentSnapshot>[];
          for (final ref in userRefs) {
            userSnaps.add(await transaction.get(ref));
          }

          final Map<String, DocumentSnapshot> linkedSubSnaps = {};
          for (final u in chunk) {
            final subId = u.activeSubscriptionId;
            if (subId != null && subId.isNotEmpty && !linkedSubSnaps.containsKey(subId)) {
              linkedSubSnaps[subId] = await transaction.get(dbRefs.globalUserSubscriptionsRef.doc(subId));
            }
          }

          // 2. Tahap VERIFY & WRITE atomik
          for (int idx = 0; idx < chunk.length; idx++) {
            final latestSnap = userSnaps[idx];
            if (!latestSnap.exists) continue;

            final latestUser = UserModel.fromFirestore(latestSnap);
            final currentEnd = latestUser.subscriptionEndDate;
            // Skip jika ternyata baru diperpanjang atau sudah jadi free
            if (latestUser.subscriptionTier.toLowerCase() == 'free' || currentEnd == null || !currentEnd.toDate().isBefore(now)) {
              continue;
            }

            transaction.set(
              userRefs[idx],
              {'subscription_tier': 'free'},
              SetOptions(merge: true),
            );
            downgradedCount++;

            final subId = latestUser.activeSubscriptionId;
            if (subId != null && subId.isNotEmpty) {
              final subSnap = linkedSubSnaps[subId];
              if (subSnap != null && subSnap.exists) {
                final subData = subSnap.data() as Map<String, dynamic>? ?? {};
                if (subData['status'] != 'expired') {
                  transaction.update(dbRefs.globalUserSubscriptionsRef.doc(subId), {
                    'status': 'expired',
                    'updated_at': nowTs,
                  });
                  expiredSubDocs++;
                }
              }
            }
          }
        });
      }

      if (context.mounted) {
        AppSnackbar.success(
          context,
          'Resinkronisasi selesai: $downgradedCount akun diubah ke Free${expiredSubDocs > 0 ? ' ($expiredSubDocs riwayat subscription ditandai expired)' : ''}.',
        );
      }
      await fetchSubscriptions(resetPage: false);
    } catch (e) {
      debugPrint('Error resyncing expired subscriptions: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Gagal resinkronisasi subscription: $e');
      }
    } finally {
      isResyncing.value = false;
      resyncProgressText.value = '';
    }
  }

  SchoolModel? schoolFor(UserModel user) => schoolsMap[user.schoolId ?? ''];
  AgencyModel? agencyFor(UserModel user) {
    final school = schoolFor(user);
    return agenciesMap[school?.agencyId ?? user.agencyId ?? ''];
  }
}
