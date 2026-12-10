import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class FeatureModuleListController extends GetxController {
  final BuildContext context;
  FeatureModuleListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  // -----------------------------------------------------------------
  // Data
  // -----------------------------------------------------------------
  final items = <FeatureModuleModel>[].obs; // Full list
  final filteredItems = <FeatureModuleModel>[].obs; // Searched + sorted

  // -----------------------------------------------------------------
  // UI State
  // -----------------------------------------------------------------
  final isLoading = false.obs;
  final firstLoading = true.obs;

  // -----------------------------------------------------------------
  // Search
  // -----------------------------------------------------------------
  final searchController = TextEditingController();
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();

    // Real-time search as user types
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
      print('testing');
      _applySearchAndSort();
    });

    loadAll();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // -----------------------------------------------------------------
  // Load all data once
  // -----------------------------------------------------------------
  Future<void> loadAll() async {
    firstLoading.value = true;
    isLoading.value = true;

    try {
      final snapshot = await dbRefs.featureModuleRef.get();
      final List<FeatureModuleModel> fetched = snapshot.docs.map((doc) => FeatureModuleModel.fromFirestore(doc)).toList();

      items.assignAll(fetched);
      _applySearchAndSort(); // initial sort
    } catch (e) {
      debugPrint('Error loading feature modules: $e');
      AppSnackbar.error(context, AppHelper.translate('load_failed'));
    } finally {
      isLoading.value = false;
      firstLoading.value = false;
    }
  }

  // -----------------------------------------------------------------
  // Client-side search + sort by order
  // -----------------------------------------------------------------
  void _applySearchAndSort() {
    final query = searchQuery.value;

    List<FeatureModuleModel> result = items;

    // Search in title, label, slug
    if (query.isNotEmpty) {
      result = items.where((item) {
        return (item.title?.toLowerCase().contains(query) ?? false) || (item.label?.toLowerCase().contains(query) ?? false) || (item.slug?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    // Sort by `order` (ascending), fallback to title
    result.sort((a, b) {
      final orderA = a.order ?? 999999;
      final orderB = b.order ?? 999999;
      if (orderA != orderB) return orderA.compareTo(orderB);
      return (a.title ?? '').compareTo(b.title ?? '');
    });

    filteredItems.assignAll(result);
  }

  // -----------------------------------------------------------------
  // Refresh
  // -----------------------------------------------------------------
  Future<void> refreshData() => loadAll();

  // -----------------------------------------------------------------
  // Delete
  // -----------------------------------------------------------------
  Future<bool> deleteData({
    required FeatureModuleModel data,
    required BuildContext context,
  }) async {
    if (data.id == null) return false;

    try {
      await dbRefs.featureModuleRef.doc(data.id).delete();

      items.remove(data);
      _applySearchAndSort();

      AppSnackbar.success(context, AppHelper.translate('deleted_successfully'));
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      AppSnackbar.error(context, AppHelper.translate('delete_failed'));
      return false;
    }
  }
}
