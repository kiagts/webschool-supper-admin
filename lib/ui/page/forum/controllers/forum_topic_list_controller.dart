// forum_topic_list_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/firebase_service.dart';

import '../../../../model/forum/forum_topic_model.dart';
import '../../../../model/user/user_model.dart'; // Pastikan path AppService sesuai

class ForumTopicListController extends GetxController {
  final BuildContext context;
  ForumTopicListController({required this.context});

  final dbRefs = Get.find<FirestoreReferences>();

  final _allItems = RxList<ForumTopicModel>([]);
  final _allDocs = RxList<DocumentSnapshot>([]);

  final searchQuery = RxString('');
  final firstLoading = RxBool(true);
  final isLoadingMore = RxBool(false);
  final hasMorePages = RxBool(true);

  final int pageSize = 30;
  int _currentPage = 0;

  late final filteredItems = RxList<ForumTopicModel>();

  @override
  void onInit() {
    super.onInit();
    getAllData();
    ever(searchQuery, (_) => _applyClientFilterAndPaginate(reset: true));
  }

  Future<void> getAllData() async {
    if (isLoadingMore.value) return;
    firstLoading.value = true;
    try {
      final snap = await dbRefs.forumTopicRef.orderBy('created_at', descending: true).get();
      final List<ForumTopicModel> tmp = snap.docs.map((doc) => ForumTopicModel.fromFirestore(doc)).toList();

      _allDocs.assignAll(snap.docs);
      _allItems.assignAll(tmp);
      _applyClientFilterAndPaginate(reset: true);
    } catch (e) {
      debugPrint('Error loading forum topics: $e');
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

  void _applyClientFilterAndPaginate({required bool reset}) {
    if (reset) {
      _currentPage = 0;
      filteredItems.clear();
    }

    final List<ForumTopicModel> source = _allItems;
    final List<ForumTopicModel> filtered = searchQuery.value.isEmpty
        ? source
        : source.where((topic) {
            final q = searchQuery.value.toLowerCase();
            return topic.name.toLowerCase().contains(q) || topic.description.toLowerCase().contains(q);
          }).toList();

    final start = _currentPage * pageSize;
    final end = start + pageSize;
    final pageSlice = filtered.length > start ? filtered.sublist(start, end.clamp(0, filtered.length)) : <ForumTopicModel>[];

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

  Future<bool> saveTopic({required ForumTopicModel topic, bool isEdit = false}) async {
    try {
      if (isEdit && topic.id != null) {
        await dbRefs.forumTopicRef.doc(topic.id).update(topic.toFirestore());
        final idx = _allItems.indexWhere((e) => e.id == topic.id);
        if (idx != -1) _allItems[idx] = topic;
      } else {
        final docRef = await dbRefs.forumTopicRef.add(topic.toFirestore());
        final newTopic = ForumTopicModel(
          id: docRef.id,
          name: topic.name,
          description: topic.description,
          moderatorIds: topic.moderatorIds,
          coverImage: topic.coverImage,
          createdAt: topic.createdAt,
          status: topic.status,
        );
        _allItems.insert(0, newTopic);
      }
      _applyClientFilterAndPaginate(reset: true);
      return true;
    } catch (e) {
      debugPrint('Save topic failed: $e');
      return false;
    }
  }

  Future<bool> deleteData({required ForumTopicModel data, required BuildContext context}) async {
    try {
      await dbRefs.forumTopicRef.doc(data.id).delete();
      final masterIdx = _allItems.indexWhere((e) => e.id == data.id);
      if (masterIdx != -1) _allItems.removeAt(masterIdx);
      _applyClientFilterAndPaginate(reset: true);
      return true;
    } catch (e) {
      debugPrint('Delete topic failed: $e');
      return false;
    }
  }

  // === NEW: FUNGSI MODERATOR ===
  Future<List<UserModel>> searchUsers(String query) async {
    if (query.length < 3) return [];
    try {
      // Menggunakan array search_index (jika ada) atau nama secara manual
      final queryLower = query.toLowerCase();
      final snap = await dbRefs.userRef.where('search_index', arrayContains: queryLower).limit(10).get();
      return snap.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Search user error: $e');
      return [];
    }
  }

  Future<List<UserModel>> getModeratorsDetails(List<String> moderatorIds) async {
    if (moderatorIds.isEmpty) return [];
    try {
      return await FirebaseService.getItemsByListId<UserModel>(
        collectionRef: dbRefs.userRef,
        listIds: moderatorIds,
        fromFirestore: (doc) => UserModel.fromFirestore(doc),
        field: 'id',
      );
    } catch (e) {
      debugPrint('Error getting mods: $e');
      return [];
    }
  }

  Future<bool> updateModerators(ForumTopicModel topic, List<String> updatedModIds) async {
    try {
      await dbRefs.forumTopicRef.doc(topic.id).update({'moderator_ids': updatedModIds});

      // Update local state
      final idx = _allItems.indexWhere((e) => e.id == topic.id);
      if (idx != -1) {
        _allItems[idx] = ForumTopicModel(
          id: topic.id,
          name: topic.name,
          description: topic.description,
          moderatorIds: updatedModIds,
          coverImage: topic.coverImage,
          createdAt: topic.createdAt,
          status: topic.status,
        );
        _applyClientFilterAndPaginate(reset: true);
      }
      return true;
    } catch (e) {
      debugPrint('Error updating moderators: $e');
      return false;
    }
  }
}
