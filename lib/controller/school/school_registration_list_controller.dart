// school_registration_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/model/school/school_registration_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/widget.dart'; // Pastikan NotificationWidget ada di sini

class SchoolRegistrationListController extends GetxController {
  final BuildContext context;
  SchoolRegistrationListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final items = <SchoolRegistrationModel>[].obs;

  // === TAB STATE ===
  // 'pending', 'approved', 'rejected'
  final selectedTab = 'pending'.obs;

  // Search
  final searchQuery = ''.obs;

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

  void changeTab(String tabStatus) {
    if (selectedTab.value == tabStatus) return;
    selectedTab.value = tabStatus;
    searchQuery.value = ''; // Reset pencarian saat pindah tab
    loadInitial();
  }

  Future<void> loadInitial() async {
    firstLoading.value = true;
    _lastDocument = null;
    await _fetchPage(isRefresh: true);
    firstLoading.value = false;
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
      Query query = dbRefs.schoolRegistrationRef.where('status', isEqualTo: selectedTab.value);

      if (searchQuery.value.isNotEmpty) {
        final lower = searchQuery.value.toLowerCase().trim();
        query = query.where('institution_code', isEqualTo: lower);
      }

      query = query.orderBy('created_at', descending: true).limit(pageSize);

      if (_lastDocument != null && !isRefresh) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.get();
      final List<SchoolRegistrationModel> newItems = snapshot.docs.map((doc) => SchoolRegistrationModel.fromFirestore(doc)).toList();

      if (isRefresh) {
        items.assignAll(newItems);
      } else {
        items.addAll(newItems);
      }

      _lastDocument = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      hasMorePages.value = newItems.length == pageSize;
    } catch (e) {
      debugPrint('Error loading registrations: $e');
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

  // Menampilkan Custom Loading
  void _showLoading(BuildContext ctx) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (BuildContext context) => const Center(child: CircularProgressIndicator()),
    );
  }

  // === APPROVE REGISTRATION ===
  Future<void> approveRegistration(SchoolRegistrationModel registration) async {
    try {
      _showLoading(context);

      final schoolRef = dbRefs.schoolRef.doc();
      final newSchool = SchoolModel(
        id: schoolRef.id,
        name: registration.schoolName,
        institutionCode: registration.institutionCode,
        domain: registration.domain,
        email: registration.adminEmail,
        phone: registration.contactPhone,
        address: registration.address,
        logo: registration.logo,
        runningYear: registration.runningYear,
        createdAt: Timestamp.now(),
      );

      final batch = FirebaseFirestore.instance.batch();
      batch.set(schoolRef, newSchool.toFirestore(exceptNull: true));
      batch.update(dbRefs.schoolRegistrationRef.doc(registration.id), {
        'status': 'approved',
        'updated_at': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      Navigator.pop(context); // Tutup loading
      NotificationWidget(title: 'Success', description: '${registration.schoolName} has been approved.').success(context);

      items.remove(registration);
    } catch (e) {
      Navigator.pop(context); // Tutup loading jika gagal
      NotificationWidget(title: 'Error', description: 'Failed to approve registration.').error(context);
      debugPrint('Approve error: $e');
    }
  }

  // === DECLINE REGISTRATION ===
  Future<void> declineRegistration(SchoolRegistrationModel registration, String reason) async {
    try {
      _showLoading(context);

      await dbRefs.schoolRegistrationRef.doc(registration.id).update({
        'status': 'rejected',
        'rejection_reason': reason,
        'updated_at': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context); // Tutup loading
      NotificationWidget(title: 'Declined', description: 'Registration has been rejected.').success(context);

      items.remove(registration);
    } catch (e) {
      Navigator.pop(context); // Tutup loading jika gagal
      NotificationWidget(title: 'Error', description: 'Failed to decline registration.').error(context);
    }
  }

  Future<void> refreshData() async {
    await loadInitial();
  }
}
