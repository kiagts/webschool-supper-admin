import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teraschool/model/forum/forum_post_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';

class ForumPostListController extends GetxController {
  final BuildContext context;
  ForumPostListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final _allItems = RxList<ForumPostModel>([]);
  final _allDocs = RxList<DocumentSnapshot>([]);

  final searchQuery = RxString('');
  final statusFilter = RxString('all'); // all | pinned | active
  final firstLoading = RxBool(true);
  final isLoadingMore = RxBool(false);
  final hasMorePages = RxBool(true);

  // Statistik ringkas real-time
  final totalPosts = RxInt(0);
  final pinnedPosts = RxInt(0);
  final totalReplies = RxInt(0);
  final totalViews = RxInt(0);
  final totalUpvotes = RxInt(0);
  final uniqueTopics = RxInt(0);

  final int pageSize = 30;
  int _currentPage = 0;

  late final filteredItems = RxList<ForumPostModel>();
  final totalFilteredCount = RxInt(0);

  @override
  void onInit() {
    super.onInit();
    getAllData();
    everAll([searchQuery, statusFilter], (_) => _applyClientFilterAndPaginate(reset: true));
  }

  void _recomputeStats() {
    totalPosts.value = _allItems.length;
    int pinned = 0;
    int replies = 0;
    int views = 0;
    int upvotes = 0;
    final Set<String> topics = <String>{};

    for (final post in _allItems) {
      if (post.isPinned) pinned++;
      replies += post.replies ?? 0;
      views += post.views ?? 0;
      upvotes += post.upvotes ?? 0;
      final topic = post.topicName.trim();
      if (topic.isNotEmpty) topics.add(topic);
    }

    pinnedPosts.value = pinned;
    totalReplies.value = replies;
    totalViews.value = views;
    totalUpvotes.value = upvotes;
    uniqueTopics.value = topics.length;
  }

  Future<void> getAllData() async {
    if (isLoadingMore.value) return;
    firstLoading.value = true;
    try {
      // Mengambil data berdasarkan waktu pembuatan terbaru
      final snap = await dbRefs.forumPostsRef.orderBy('created_at', descending: true).get();
      final List<ForumPostModel> tmp = snap.docs.map((doc) => ForumPostModel.fromFirestore(doc)).toList();
      _allDocs.assignAll(snap.docs);
      _allItems.assignAll(tmp);
      _recomputeStats();
      _applyClientFilterAndPaginate(reset: true);
    } catch (e) {
      debugPrint('Error loading all forum posts: $e');
    } finally {
      firstLoading.value = false;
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

  void setStatusFilter(String value) {
    if (statusFilter.value == value) return;
    statusFilter.value = value;
  }

  void _applyClientFilterAndPaginate({required bool reset}) {
    if (reset) {
      _currentPage = 0;
      filteredItems.clear();
    }

    final String q = searchQuery.value.toLowerCase();
    final String f = statusFilter.value;

    final List<ForumPostModel> filtered = _allItems.where((post) {
      if (f == 'pinned' && !post.isPinned) return false;
      if (f == 'active' && (post.replies ?? 0) <= 0) return false;
      if (q.isEmpty) return true;
      return post.title.toLowerCase().contains(q) || post.authorName.toLowerCase().contains(q) || post.topicName.toLowerCase().contains(q) || post.type.toLowerCase().contains(q);
    }).toList();

    totalFilteredCount.value = filtered.length;

    final start = _currentPage * pageSize;
    final end = start + pageSize;
    final pageSlice = filtered.length > start ? filtered.sublist(start, end.clamp(0, filtered.length)) : <ForumPostModel>[];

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

  Future<bool> deleteData({required ForumPostModel data, required BuildContext context}) async {
    try {
      await dbRefs.forumPostsRef.doc(data.id).delete();
      final masterIdx = _allItems.indexWhere((e) => e.id == data.id);
      if (masterIdx != -1) _allItems.removeAt(masterIdx);
      _recomputeStats();
      _applyClientFilterAndPaginate(reset: true);
      return true;
    } catch (e) {
      debugPrint('Delete failed: $e');
      return false;
    }
  }
}
