// global_transaction_report_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/model/finance/global_transaction_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/model/subscription/user_subscription_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/firebase_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class TxTrendPoint {
  final String label;
  final double revenue;
  final int count;
  TxTrendPoint(this.label, this.revenue, this.count);
}

class TxMetricPoint {
  final String label;
  final double value;
  TxMetricPoint(this.label, this.value);
}

class GlobalTransactionReportController extends GetxController {
  final BuildContext context;
  GlobalTransactionReportController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  // Items & Hydrated Relations
  final items = <GlobalTransactionModel>[].obs;
  final schoolsMap = <String, SchoolModel>{}.obs;
  final agenciesMap = <String, AgencyModel>{}.obs;

  // Filters & UI toggles
  final searchQuery = ''.obs;
  final selectedAgencyId = RxnString();
  final selectedSchoolId = RxnString();
  final selectedStatus = Rxn<GlobalTransactionStatus>();
  final selectedCategory = Rxn<GlobalTransactionCategory>();
  final selectedGatewayFilter = RxnString(); // null | 'bank' | 'midtrans' | 'other'
  final showCharts = true.obs;
  final rightChartTab = 0.obs; // 0 = Category Donut, 1 = Gateway Bar

  // Progressive Filter Lists
  final filterAgencies = <AgencyModel>[].obs;
  final filterSchools = <SchoolModel>[].obs;
  final isLoadingFilters = false.obs;

  // Executive KPIs
  final totalTransactions = 0.obs;
  final totalSucceededCount = 0.obs;
  final totalSucceededRevenue = 0.0.obs;
  final averageTicketSize = 0.0.obs;
  final successRatePercent = 0.0.obs;
  final totalPendingCount = 0.obs;
  final totalPendingAmount = 0.0.obs;
  final totalFailedOrRefunded = 0.obs;

  // Interactive Chart Datasets
  final dailyRevenueSeries = <TxTrendPoint>[].obs;
  final categoryRevenueSeries = <TxMetricPoint>[].obs;
  final gatewayRevenueSeries = <TxMetricPoint>[].obs;

  // Pagination
  final int pageSize = 25;
  final currentPage = 1.obs;
  final totalPages = 1.obs;
  final totalFilteredCount = 0.obs;
  final isLoadingPage = false.obs;
  final isProcessingAction = false.obs;

  List<GlobalTransactionModel> _allFilteredCache = [];

  @override
  void onInit() {
    super.onInit();
    fetchTransactions(resetPage: true);
    debounce(
      searchQuery,
      (_) => _applyLocalFiltersAndPaginate(1),
      time: const Duration(milliseconds: 350),
    );
  }

  Future<void> fetchTransactions({bool resetPage = true}) async {
    isLoadingPage.value = true;
    try {
      Query query = dbRefs.globalTransactionsRef;

      if (selectedSchoolId.value != null) {
        query = query.where('school_id', isEqualTo: selectedSchoolId.value);
      } else if (selectedAgencyId.value != null) {
        query = query.where('agency_id', isEqualTo: selectedAgencyId.value);
      }
      if (selectedStatus.value != null) {
        query = query.where('status', isEqualTo: selectedStatus.value!.name);
      }
      if (selectedCategory.value != null) {
        query = query.where('category', isEqualTo: selectedCategory.value!.name);
      }

      final snap = await query.get();
      final fetched = snap.docs.map((d) => GlobalTransactionModel.fromFirestore(d)).toList();

      fetched.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _hydrateRelations(fetched);

      _allFilteredCache = fetched;
      _recalculateStatsAndCharts(fetched);
      _applyLocalFiltersAndPaginate(resetPage ? 1 : currentPage.value);
    } catch (e) {
      debugPrint('Error fetching global transactions: $e');
      if (context.mounted) {
        AppSnackbar.error(context, 'Gagal memuat global transactions: $e');
      }
    } finally {
      isLoadingPage.value = false;
    }
  }

  void _recalculateStatsAndCharts(List<GlobalTransactionModel> list) {
    final now = DateTime.now();
    totalTransactions.value = list.length;

    double revenue = 0.0;
    int succeededCnt = 0;
    int pendingCnt = 0;
    double pendingAmt = 0.0;
    int failedCnt = 0;

    final dayFmt = DateFormat('dd MMM');
    final startDay = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 13));
    final Map<String, double> dayRev = {};
    final Map<String, int> dayCnt = {};
    for (int i = 0; i < 14; i++) {
      final k = dayFmt.format(startDay.add(Duration(days: i)));
      dayRev[k] = 0.0;
      dayCnt[k] = 0;
    }

    final Map<String, double> catRev = {};
    final Map<String, double> gwRev = {};

    for (final tx in list) {
      if (tx.status == GlobalTransactionStatus.succeeded && tx.type == GlobalTransactionType.income) {
        succeededCnt++;
        revenue += tx.amount;

        final dk = dayFmt.format(tx.createdAt.toDate());
        if (dayRev.containsKey(dk)) {
          dayRev[dk] = (dayRev[dk] ?? 0.0) + tx.amount;
          dayCnt[dk] = (dayCnt[dk] ?? 0) + 1;
        }

        final catLabel = tx.category.name[0].toUpperCase() + tx.category.name.substring(1);
        catRev[catLabel] = (catRev[catLabel] ?? 0.0) + tx.amount;

        final gwLabel = isBankTransfer(tx)
            ? 'Bank Transfer'
            : (tx.gateway.toLowerCase().contains('midtrans') ? 'Midtrans' : tx.gateway);
        gwRev[gwLabel] = (gwRev[gwLabel] ?? 0.0) + tx.amount;
      } else if (tx.status == GlobalTransactionStatus.pending) {
        pendingCnt++;
        pendingAmt += tx.amount;
      } else if (tx.status == GlobalTransactionStatus.failed ||
          tx.status == GlobalTransactionStatus.refunded ||
          tx.status == GlobalTransactionStatus.cancelled) {
        failedCnt++;
      }
    }

    totalSucceededCount.value = succeededCnt;
    totalSucceededRevenue.value = revenue;
    averageTicketSize.value = succeededCnt == 0 ? 0.0 : revenue / succeededCnt;
    successRatePercent.value = list.isEmpty ? 0.0 : (succeededCnt / list.length) * 100.0;
    totalPendingCount.value = pendingCnt;
    totalPendingAmount.value = pendingAmt;
    totalFailedOrRefunded.value = failedCnt;

    dailyRevenueSeries.assignAll(
      dayRev.keys.map((k) => TxTrendPoint(k, dayRev[k] ?? 0.0, dayCnt[k] ?? 0)).toList(),
    );

    final sortedCats = catRev.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    categoryRevenueSeries.assignAll(sortedCats.map((e) => TxMetricPoint(e.key, e.value)).toList());

    final sortedGws = gwRev.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    gatewayRevenueSeries.assignAll(sortedGws.map((e) => TxMetricPoint(e.key, e.value)).toList());
  }

  void _applyLocalFiltersAndPaginate(int targetPage) {
    final q = searchQuery.value.toLowerCase().trim();
    final gwFilter = selectedGatewayFilter.value;

    List<GlobalTransactionModel> filtered = _allFilteredCache.where((tx) {
      if (gwFilter != null) {
        final gw = tx.gateway.toLowerCase();
        if (gwFilter == 'bank' && !isBankTransfer(tx)) return false;
        if (gwFilter == 'midtrans' && !gw.contains('midtrans')) return false;
        if (gwFilter == 'other' && (isBankTransfer(tx) || gw.contains('midtrans'))) return false;
      }

      if (q.isNotEmpty) {
        final school = schoolsMap[tx.schoolId];
        final agency = agenciesMap[tx.agencyId ?? school?.agencyId ?? ''];
        final match = tx.id.toLowerCase().contains(q) ||
            (tx.orderId?.toLowerCase().contains(q) ?? false) ||
            (tx.referenceId?.toLowerCase().contains(q) ?? false) ||
            tx.userName.toLowerCase().contains(q) ||
            tx.senderName.toLowerCase().contains(q) ||
            tx.itemName.toLowerCase().contains(q) ||
            tx.gateway.toLowerCase().contains(q) ||
            (school?.name?.toLowerCase().contains(q) ?? false) ||
            (agency?.name?.toLowerCase().contains(q) ?? false);
        if (!match) return false;
      }
      return true;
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

  Future<void> _hydrateRelations(List<GlobalTransactionModel> txs) async {
    final schoolIds = txs.map((e) => e.schoolId).where((id) => id.isNotEmpty && !schoolsMap.containsKey(id)).toSet().toList();
    if (schoolIds.isNotEmpty) {
      final fetched = await FirebaseService.getItemsByListId<SchoolModel>(
        collectionRef: dbRefs.schoolRef,
        listIds: schoolIds,
        fromFirestore: (doc) => SchoolModel.fromFirestore(doc),
      );
      for (final sc in fetched) {
        if (sc.id != null) schoolsMap[sc.id!] = sc;
      }
    }

    final agencyIds = <String>{};
    for (final tx in txs) {
      final aid = tx.agencyId ?? schoolsMap[tx.schoolId]?.agencyId;
      if (aid != null && aid.isNotEmpty && !agenciesMap.containsKey(aid)) {
        agencyIds.add(aid);
      }
    }
    if (agencyIds.isNotEmpty) {
      final fetched = await FirebaseService.getItemsByListId<AgencyModel>(
        collectionRef: dbRefs.agencyRef,
        listIds: agencyIds.toList(),
        fromFirestore: (doc) => AgencyModel.fromFirestore(doc),
      );
      for (final ag in fetched) {
        if (ag.id != null) agenciesMap[ag.id!] = ag;
      }
    }
  }

  Future<void> loadFilterAgencies() async {
    if (filterAgencies.isNotEmpty) return;
    isLoadingFilters.value = true;
    try {
      final snap = await dbRefs.agencyRef.get();
      final list = snap.docs.map((doc) => AgencyModel.fromFirestore(doc)).toList();
      list.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
      filterAgencies.assignAll(list);
    } catch (e) {
      debugPrint('Error loading agencies: $e');
    } finally {
      isLoadingFilters.value = false;
    }
  }

  Future<void> loadFilterSchoolsByAgency(String agencyId) async {
    isLoadingFilters.value = true;
    try {
      final snap = await dbRefs.schoolRef.where('agency_id', isEqualTo: agencyId).get();
      final list = snap.docs.map((doc) => SchoolModel.fromFirestore(doc)).toList();
      list.sort((a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()));
      filterSchools.assignAll(list);
    } catch (e) {
      debugPrint('Error loading schools: $e');
    } finally {
      isLoadingFilters.value = false;
    }
  }

  void applyInstitutionFilter({String? agencyId, String? schoolId}) {
    selectedAgencyId.value = agencyId;
    selectedSchoolId.value = schoolId;
    fetchTransactions(resetPage: true);
  }

  void setStatusFilter(GlobalTransactionStatus? status) {
    selectedStatus.value = status;
    fetchTransactions(resetPage: true);
  }

  void setCategoryFilter(GlobalTransactionCategory? category) {
    selectedCategory.value = category;
    fetchTransactions(resetPage: true);
  }

  void setGatewayFilter(String? gw) {
    selectedGatewayFilter.value = gw;
    _applyLocalFiltersAndPaginate(1);
  }

  void quickFilterPendingBank() {
    selectedStatus.value = GlobalTransactionStatus.pending;
    selectedGatewayFilter.value = 'bank';
    fetchTransactions(resetPage: true);
  }

  void search(String query) {
    if (searchQuery.value == query.trim()) return;
    searchQuery.value = query.trim();
  }

  void clearAllFilters() {
    selectedAgencyId.value = null;
    selectedSchoolId.value = null;
    selectedStatus.value = null;
    selectedCategory.value = null;
    selectedGatewayFilter.value = null;
    searchQuery.value = '';
    fetchTransactions(resetPage: true);
  }

  Future<void> approveTransaction(GlobalTransactionModel tx, {String? adminNote, int? overrideDurationDays}) async {
    if (tx.status == GlobalTransactionStatus.succeeded) return;
    isProcessingAction.value = true;

    try {
      final now = DateTime.now();
      final nowTs = Timestamp.now();
      final adminUser = Get.isRegistered<UserController>() ? Get.find<UserController>().userData.value : null;

      final updatedMetadata = Map<String, dynamic>.from(tx.gatewayMetadata);
      updatedMetadata['approved_by'] = adminUser?.id ?? 'super_admin';
      updatedMetadata['approved_by_name'] = adminUser?.name ?? 'Super Admin';
      updatedMetadata['approved_at'] = now.toIso8601String();
      if (adminNote != null && adminNote.isNotEmpty) {
        updatedMetadata['admin_note'] = adminNote;
      }

      final batch = FirebaseFirestore.instance.batch();

      batch.update(dbRefs.globalTransactionsRef.doc(tx.id), {
        'status': GlobalTransactionStatus.succeeded.name,
        'completed_at': nowTs,
        'gateway_metadata': updatedMetadata,
      });

      if (tx.category == GlobalTransactionCategory.subscription && tx.userId.isNotEmpty) {
        int durationDays = overrideDurationDays ?? (tx.gatewayMetadata['duration_days'] as num?)?.toInt() ?? 30;
        String tier = (tx.gatewayMetadata['tier'] as String?) ?? 'premium';

        if (overrideDurationDays == null && tx.itemId != null && tx.itemId!.isNotEmpty) {
          final pkgDoc = await dbRefs.packageRef.doc(tx.itemId).get();
          if (pkgDoc.exists) {
            final pkgData = pkgDoc.data() as Map<String, dynamic>? ?? {};
            durationDays = (pkgData['duration_days'] as num?)?.toInt() ??
                (pkgData['durationDays'] as num?)?.toInt() ??
                durationDays;
            tier = (pkgData['tier'] as String?) ?? tier;
          }
        }

        final existingSubSnap = await dbRefs.globalUserSubscriptionsRef
            .where('user_id', isEqualTo: tx.userId)
            .where('status', isEqualTo: SubscriptionStatus.active.name)
            .limit(1)
            .get();

        final DateTime periodStart = now;
        DateTime periodEnd = now.add(Duration(days: durationDays));
        DocumentReference subDocRef;

        if (existingSubSnap.docs.isNotEmpty) {
          final existingSub = UserSubscriptionModel.fromFirestore(existingSubSnap.docs.first);
          subDocRef = existingSubSnap.docs.first.reference;
          final baseDate = existingSub.currentPeriodEnd.toDate().isAfter(now) ? existingSub.currentPeriodEnd.toDate() : now;
          periodEnd = baseDate.add(Duration(days: durationDays));

          batch.update(subDocRef, {
            'package_id': tx.itemId ?? existingSub.packageId,
            'package_name': tx.itemName,
            'tier': tier,
            'status': SubscriptionStatus.active.name,
            'current_period_end': Timestamp.fromDate(periodEnd),
            'granted_by': 'admin_manual_bank',
            'latest_transaction_id': tx.id,
            if (adminNote != null && adminNote.isNotEmpty) 'notes': adminNote,
            'updated_at': nowTs,
          });
        } else {
          subDocRef = dbRefs.globalUserSubscriptionsRef.doc();
          final newSub = UserSubscriptionModel(
            id: subDocRef.id,
            userId: tx.userId,
            schoolId: tx.schoolId.isNotEmpty ? tx.schoolId : null,
            packageId: tx.itemId,
            packageName: tx.itemName,
            tier: tier,
            status: SubscriptionStatus.active,
            currentPeriodStart: Timestamp.fromDate(periodStart),
            currentPeriodEnd: Timestamp.fromDate(periodEnd),
            grantedBy: 'admin_manual_bank',
            latestTransactionId: tx.id,
            notes: adminNote ?? 'Disetujui oleh Super Admin (${tx.gateway})',
            createdAt: nowTs,
            updatedAt: nowTs,
          );
          batch.set(subDocRef, newSub.toFirestore());
        }

        batch.set(
          dbRefs.userRef.doc(tx.userId),
          {
            'subscription_tier': tier,
            'subscription_end_date': Timestamp.fromDate(periodEnd),
            'active_subscription_id': subDocRef.id,
            'subscription_details': {
              'package_id': tx.itemId,
              'package_name': tx.itemName,
              'start_date': Timestamp.fromDate(periodStart),
              'end_date': Timestamp.fromDate(periodEnd),
              'status': SubscriptionStatus.active.name,
            },
          },
          SetOptions(merge: true),
        );
      }

      await batch.commit();
      if (context.mounted) {
        AppSnackbar.success(
          context,
          tx.category == GlobalTransactionCategory.subscription
              ? 'Transaksi disetujui & langganan user berhasil diaktifkan.'
              : 'Transaksi berhasil disetujui.',
        );
      }
      await fetchTransactions(resetPage: false);
    } catch (e) {
      debugPrint('Error approving transaction: $e');
      if (context.mounted) AppSnackbar.error(context, 'Gagal menyetujui transaksi: $e');
    } finally {
      isProcessingAction.value = false;
    }
  }

  Future<void> rejectTransaction(GlobalTransactionModel tx, {required String reason}) async {
    isProcessingAction.value = true;
    try {
      final adminUser = Get.isRegistered<UserController>() ? Get.find<UserController>().userData.value : null;
      final updatedMetadata = Map<String, dynamic>.from(tx.gatewayMetadata);
      updatedMetadata['rejected_by'] = adminUser?.id ?? 'super_admin';
      updatedMetadata['rejected_by_name'] = adminUser?.name ?? 'Super Admin';
      updatedMetadata['rejected_at'] = DateTime.now().toIso8601String();
      updatedMetadata['rejection_reason'] = reason;

      await dbRefs.globalTransactionsRef.doc(tx.id).update({
        'status': GlobalTransactionStatus.failed.name,
        'gateway_metadata': updatedMetadata,
      });

      if (context.mounted) {
        AppSnackbar.success(context, 'Transaksi ditolak.');
      }
      await fetchTransactions(resetPage: false);
    } catch (e) {
      debugPrint('Error rejecting transaction: $e');
      if (context.mounted) AppSnackbar.error(context, 'Gagal menolak transaksi: $e');
    } finally {
      isProcessingAction.value = false;
    }
  }

  bool isBankTransfer(GlobalTransactionModel tx) {
    final g = tx.gateway.toLowerCase();
    return g.contains('bank') || g.contains('manual') || g.contains('transfer');
  }

  String? extractProofUrl(GlobalTransactionModel tx) {
    const keys = ['proof_url', 'receipt_url', 'transfer_proof', 'proofImage', 'proof_image', 'image_url', 'attachment_url'];
    for (final k in keys) {
      final v = tx.gatewayMetadata[k];
      if (v is String && v.startsWith('http')) return v;
    }
    return null;
  }

  SchoolModel? schoolFor(GlobalTransactionModel tx) => schoolsMap[tx.schoolId];
  AgencyModel? agencyFor(GlobalTransactionModel tx) => agenciesMap[tx.agencyId ?? schoolsMap[tx.schoolId]?.agencyId ?? ''];

  String formatCurrency(double amount, String currency) {
    final symbol = currency.toUpperCase() == 'IDR' ? 'Rp ' : '$currency ';
    return '$symbol${NumberFormat('#,###', 'id_ID').format(amount)}';
  }

  String formatCompactCurrency(double amount) {
    if (amount >= 1000000000) return 'Rp ${(amount / 1000000000).toStringAsFixed(2)} M';
    if (amount >= 1000000) return 'Rp ${(amount / 1000000).toStringAsFixed(1)} Jt';
    if (amount >= 1000) return 'Rp ${(amount / 1000).toStringAsFixed(0)} Rb';
    return 'Rp ${amount.toInt()}';
  }
}
