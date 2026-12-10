// dashboard_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/model/finance/global_transaction_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';

class DashboardController extends GetxController {
  final dbRefs = Get.find<FirestoreReferences>();

  final isLoading = true.obs;

  // Core KPI Counts
  final userTotal = 0.obs;
  final userActive = 0.obs;
  final userInactive = 0.obs;
  final schoolActive = 0.obs;
  final schoolTotal = 0.obs;
  final agencyTotal = 0.obs;

  // Finance & Subscription KPIs
  final totalRevenue = 0.0.obs;
  final monthlyRevenue = 0.0.obs;
  final activeSubscriptions = 0.obs;
  final pendingBankCount = 0.obs;
  final totalTransactions = 0.obs;

  // Charts & Lists
  final weeklyRegistrations = <String, int>{}.obs;
  final weeklySchoolRegistrations = <String, int>{}.obs;
  final weeklyRevenue = <String, double>{}.obs;
  final usersByRole = <String, int>{}.obs;
  final recentSchools = <SchoolModel>[].obs;
  final recentTransactions = <GlobalTransactionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    isLoading.value = true;
    try {
      await Future.wait([
        _fetchCoreCounts(),
        _fetchUsersByRole(),
        _fetchWeeklyRegistrations(),
        _fetchRecentSchools(),
        _fetchFinanceAndSubscriptions(),
      ]);
    } catch (e) {
      debugPrint('Error refreshing dashboard: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchCoreCounts() async {
    try {
      final results = await Future.wait([
        dbRefs.userRef.count().get(),
        dbRefs.userRef.where('status', isEqualTo: 'active').count().get(),
        dbRefs.schoolRef.count().get(),
        dbRefs.schoolRef.where('status', isEqualTo: 'active').count().get(),
        dbRefs.agencyRef.count().get(),
      ]);

      userTotal.value = results[0].count ?? 0;
      userActive.value = results[1].count ?? 0;
      userInactive.value = (userTotal.value - userActive.value).clamp(0, userTotal.value);
      schoolTotal.value = results[2].count ?? 0;
      schoolActive.value = results[3].count ?? 0;
      agencyTotal.value = results[4].count ?? 0;
    } catch (e) {
      debugPrint('Error fetching core counts: $e');
    }
  }

  Future<void> _fetchUsersByRole() async {
    try {
      final roles = ['student', 'teacher', 'staff', 'parent', 'admin'];
      final counts = await Future.wait(
        roles.map((r) => dbRefs.userRef.where('role', isEqualTo: r).count().get()),
      );
      final Map<String, int> roleMap = {};
      for (int i = 0; i < roles.length; i++) {
        final label = roles[i][0].toUpperCase() + roles[i].substring(1);
        roleMap[label] = counts[i].count ?? 0;
      }
      usersByRole.assignAll(roleMap);
    } catch (e) {
      debugPrint('Error fetching users by role: $e');
    }
  }

  Future<void> _fetchWeeklyRegistrations() async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
      final startTs = Timestamp.fromDate(start);

      final Map<String, int> userBuckets = {};
      final Map<String, int> schoolBuckets = {};
      final dayFmt = DateFormat('dd MMM');

      for (int i = 0; i < 7; i++) {
        final key = dayFmt.format(start.add(Duration(days: i)));
        userBuckets[key] = 0;
        schoolBuckets[key] = 0;
      }

      final snaps = await Future.wait([
        dbRefs.userRef.where('created_at', isGreaterThanOrEqualTo: startTs).get(),
        dbRefs.schoolRef.where('created_at', isGreaterThanOrEqualTo: startTs).get(),
      ]);

      for (final doc in snaps[0].docs) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final ts = data['created_at'];
        if (ts is Timestamp) {
          final key = dayFmt.format(ts.toDate());
          if (userBuckets.containsKey(key)) {
            userBuckets[key] = (userBuckets[key] ?? 0) + 1;
          }
        }
      }

      for (final doc in snaps[1].docs) {
        final data = doc.data() as Map<String, dynamic>? ?? {};
        final ts = data['created_at'];
        if (ts is Timestamp) {
          final key = dayFmt.format(ts.toDate());
          if (schoolBuckets.containsKey(key)) {
            schoolBuckets[key] = (schoolBuckets[key] ?? 0) + 1;
          }
        }
      }

      weeklyRegistrations.assignAll(userBuckets);
      weeklySchoolRegistrations.assignAll(schoolBuckets);
    } catch (e) {
      debugPrint('Error fetching weekly registrations: $e');
    }
  }

  Future<void> _fetchRecentSchools() async {
    try {
      final snap = await dbRefs.schoolRef.orderBy('created_at', descending: true).limit(6).get();
      recentSchools.assignAll(snap.docs.map((d) => SchoolModel.fromFirestore(d)).toList());
    } catch (e) {
      debugPrint('Error fetching recent schools: $e');
    }
  }

  Future<void> _fetchFinanceAndSubscriptions() async {
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final weekStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
      final dayFmt = DateFormat('dd MMM');

      final Map<String, double> revBuckets = {};
      for (int i = 0; i < 7; i++) {
        revBuckets[dayFmt.format(weekStart.add(Duration(days: i)))] = 0.0;
      }

      final results = await Future.wait([
        dbRefs.globalUserSubscriptionsRef.where('status', isEqualTo: 'active').count().get(),
        dbRefs.globalTransactionsRef.count().get(),
        dbRefs.globalTransactionsRef.where('status', isEqualTo: 'pending').get(),
        dbRefs.globalTransactionsRef.where('status', isEqualTo: 'succeeded').get(),
        dbRefs.globalTransactionsRef.orderBy('created_at', descending: true).limit(6).get(),
      ]);

      activeSubscriptions.value = (results[0] as AggregateQuerySnapshot).count ?? 0;
      totalTransactions.value = (results[1] as AggregateQuerySnapshot).count ?? 0;

      // Count pending transactions (especially manual/bank transfers)
      final pendingSnap = results[2] as QuerySnapshot;
      pendingBankCount.value = pendingSnap.docs.length;

      // Aggregate succeeded revenue (total, monthly, and 7-day trend)
      final succeededSnap = results[3] as QuerySnapshot;
      double totalRev = 0.0;
      double monthRev = 0.0;

      for (final doc in succeededSnap.docs) {
        final tx = GlobalTransactionModel.fromFirestore(doc);
        if (tx.type == GlobalTransactionType.income) {
          totalRev += tx.amount;
          final dt = tx.createdAt.toDate();
          if (!dt.isBefore(monthStart)) {
            monthRev += tx.amount;
          }
          if (!dt.isBefore(weekStart)) {
            final key = dayFmt.format(dt);
            if (revBuckets.containsKey(key)) {
              revBuckets[key] = (revBuckets[key] ?? 0.0) + tx.amount;
            }
          }
        }
      }

      totalRevenue.value = totalRev;
      monthlyRevenue.value = monthRev;
      weeklyRevenue.assignAll(revBuckets);

      final recentTxSnap = results[4] as QuerySnapshot;
      recentTransactions.assignAll(
        recentTxSnap.docs.map((d) => GlobalTransactionModel.fromFirestore(d)).toList(),
      );
    } catch (e) {
      debugPrint('Error fetching finance & subscription stats: $e');
    }
  }

  String formatRupiahCompact(double amount) {
    if (amount >= 1000000000) {
      return 'Rp ${(amount / 1000000000).toStringAsFixed(2)} M';
    } else if (amount >= 1000000) {
      return 'Rp ${(amount / 1000000).toStringAsFixed(1)} Juta';
    } else if (amount >= 1000) {
      return 'Rp ${NumberFormat('#,###', 'id_ID').format(amount)}';
    }
    return 'Rp ${amount.toInt()}';
  }
}
