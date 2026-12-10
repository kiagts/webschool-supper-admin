// article_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/article/article_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class ArticleListController extends GetxController {
  final BuildContext context;
  ArticleListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final items = <ArticleModel>[].obs;
  final filteredItems = <ArticleModel>[].obs;

  final isLoading = false.obs;
  final firstLoading = true.obs;

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedTag = RxnString();
  final availableTags = <String>[].obs;

  // Statistics
  final totalArticles = 0.obs;
  final publishedThisMonth = 0.obs;
  final uniqueTagsCount = 0.obs;
  final taggedArticlesCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text.trim().toLowerCase();
      _applySearchAndSort();
    });
    loadAll();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadAll() async {
    firstLoading.value = true;
    isLoading.value = true;

    try {
      final snapshot = await dbRefs.articlesRef.orderBy('published_at', descending: true).get();
      final List<ArticleModel> fetched = snapshot.docs.map((doc) => ArticleModel.fromFirestore(doc)).toList();

      items.assignAll(fetched);
      _recalculateStats();
      _applySearchAndSort();
    } catch (e) {
      debugPrint('Error loading articles: $e');
      if (context.mounted) {
        AppSnackbar.error(context, AppHelper.translate('load_failed'));
      }
    } finally {
      isLoading.value = false;
      firstLoading.value = false;
    }
  }

  void _recalculateStats() {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    totalArticles.value = items.length;
    publishedThisMonth.value = items.where((a) => a.publishedAt != null && !a.publishedAt!.toDate().isBefore(monthStart)).length;
    taggedArticlesCount.value = items.where((a) => a.tags.isNotEmpty).length;

    final tagSet = <String>{};
    for (final a in items) {
      for (final t in a.tags) {
        if (t.trim().isNotEmpty) tagSet.add(t.trim());
      }
    }
    final sortedTags = tagSet.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    availableTags.assignAll(sortedTags);
    uniqueTagsCount.value = sortedTags.length;
  }

  void setTagFilter(String? tag) {
    selectedTag.value = selectedTag.value == tag ? null : tag;
    _applySearchAndSort();
  }

  void _applySearchAndSort() {
    final query = searchQuery.value;
    final tagFilter = selectedTag.value?.toLowerCase();
    List<ArticleModel> result = List<ArticleModel>.from(items);

    if (tagFilter != null && tagFilter.isNotEmpty) {
      result = result.where((a) => a.tags.any((t) => t.toLowerCase() == tagFilter)).toList();
    }

    if (query.isNotEmpty) {
      result = result.where((article) {
        final title = article.title.toLowerCase();
        final tags = article.tags.map((t) => t.toLowerCase());
        return title.contains(query) || tags.any((tag) => tag.contains(query));
      }).toList();
    }

    result.sort((a, b) {
      final dateA = a.publishedAt ?? Timestamp.fromDate(DateTime(1970));
      final dateB = b.publishedAt ?? Timestamp.fromDate(DateTime(1970));
      return dateB.compareTo(dateA);
    });

    filteredItems.assignAll(result);
  }

  Future<void> refreshData() => loadAll();

  Future<bool> deleteData({
    required ArticleModel article,
    required BuildContext context,
  }) async {
    if (article.id == null) return false;

    try {
      await dbRefs.articlesRef.doc(article.id).delete();
      items.remove(article);
      filteredItems.remove(article);
      _recalculateStats();

      if (context.mounted) {
        AppSnackbar.success(context, AppHelper.translate('article_deleted'));
      }
      return true;
    } catch (e) {
      debugPrint('Delete article failed: $e');
      if (context.mounted) {
        AppSnackbar.error(context, AppHelper.translate('delete_failed'));
      }
      return false;
    }
  }
}
