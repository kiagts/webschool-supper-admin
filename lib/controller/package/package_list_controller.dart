// package_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/model/package/package_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';

class PackageListController extends GetxController {
  final BuildContext context;
  PackageListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final _allItems = RxList<PackageModel>([]);
  final _allDocs = RxList<DocumentSnapshot>([]);

  final searchQuery = RxString('');
  final onlyPopular = RxBool(false);
  final firstLoading = RxBool(true);
  final isLoadingMore = RxBool(false);
  final hasMorePages = RxBool(true);

  // Statistics
  final totalPackages = 0.obs;
  final popularPackages = 0.obs;
  final discountedPackages = 0.obs;
  final averagePrice = 0.0.obs;

  final int pageSize = 30;
  int _currentPage = 0;

  late final filteredItems = RxList<PackageModel>();

  @override
  void onInit() {
    super.onInit();
    getAllData();
    ever(searchQuery, (_) => _applyClientFilterAndPaginate(reset: true));
    ever(onlyPopular, (_) => _applyClientFilterAndPaginate(reset: true));
  }

  Future<void> getAllData() async {
    if (isLoadingMore.value) return;
    firstLoading.value = true;
    try {
      final snap = await dbRefs.packageRef.orderBy('name').get();
      final List<PackageModel> tmp = snap.docs.map((doc) => PackageModel.fromFirestore(doc)).toList();
      _allDocs.assignAll(snap.docs);
      _allItems.assignAll(tmp);
      _recalculateStats();
      _applyClientFilterAndPaginate(reset: true);
    } catch (e) {
      debugPrint('Error loading all packages: $e');
    } finally {
      firstLoading.value = false;
    }
  }

  void _recalculateStats() {
    totalPackages.value = _allItems.length;
    popularPackages.value = _allItems.where((p) => p.isPopular).length;
    discountedPackages.value = _allItems.where((p) => p.discountPrice > 0 && p.discountPrice < p.price).length;
    if (_allItems.isEmpty) {
      averagePrice.value = 0.0;
    } else {
      final sum = _allItems.fold<double>(0.0, (acc, p) => acc + (p.discountPrice > 0 ? p.discountPrice : p.price));
      averagePrice.value = sum / _allItems.length;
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

  void togglePopularFilter(bool value) {
    if (onlyPopular.value == value) return;
    onlyPopular.value = value;
  }

  void _applyClientFilterAndPaginate({required bool reset}) {
    if (reset) {
      _currentPage = 0;
      filteredItems.clear();
    }

    Iterable<PackageModel> source = _allItems;
    if (onlyPopular.value) {
      source = source.where((pkg) => pkg.isPopular);
    }
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      source = source.where((pkg) => pkg.name.toLowerCase().contains(q) || pkg.description.toLowerCase().contains(q));
    }

    final List<PackageModel> filtered = source.toList();
    final start = _currentPage * pageSize;
    final end = start + pageSize;
    final pageSlice = filtered.length > start ? filtered.sublist(start, end.clamp(0, filtered.length)) : <PackageModel>[];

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

  Future<bool> deleteData({required PackageModel data, required BuildContext context}) async {
    try {
      await dbRefs.packageRef.doc(data.id).delete();
      final masterIdx = _allItems.indexWhere((e) => e.id == data.id);
      if (masterIdx != -1) _allItems.removeAt(masterIdx);
      _recalculateStats();
      _applyClientFilterAndPaginate(reset: true);
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      return false;
    }
  }
}
