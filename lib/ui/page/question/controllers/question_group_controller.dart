import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/controller/user_controller.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/helper/capitalize.dart';
import 'package:teraschool/model/question/question_group_model.dart';
import 'package:teraschool/model/user/user_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class QuestionGroupController extends GetxController {
  final BuildContext context;
  QuestionGroupController({required this.context});

  UserModel? get user => Get.find<UserController>().userData.value;
  final dbRefs = Get.find<FirestoreReferences>();
  final items = RxList<QuestionGroupModel>([]);
  final displayItems = RxList<QuestionGroupModel>([]);
  final isLoading = RxBool(false);
  final bodyLoading = RxBool(true);
  final totalItems = RxInt(0);
  final currentPage = 1.obs;
  final hasMorePages = RxBool(false);
  final pageSize = 20;
  final titleController = TextEditingController();

  @override
  void onInit() {
    super.onInit();

    searchQuery.listen((query) {
      if (query != _lastSearchQuery) {
        _lastSearchQuery = query;
        currentPage.value = 1;
        displayItems.clear();
        updateDisplayItems();
      }
    });
    getData();
  }

  @override
  void onClose() {
    titleController.dispose();
    super.onClose();
  }

  final searchQuery = ''.obs;
  String _lastSearchQuery = '';

  Future<void> getData() async {
    if (isLoading.value) return;
    isLoading.value = true;
    bodyLoading.value = true;

    try {
      Query query = dbRefs.questionGroupRef;

      QuerySnapshot querySnapshot = await query.get();
      items.assignAll(
        querySnapshot.docs.map<QuestionGroupModel>((doc) => QuestionGroupModel.fromFirestore(doc)).toList()..sort((a, b) => (a.title ?? '').compareTo(b.title ?? '')),
      );

      totalItems.value = items.length;
      await updateDisplayItems();
    } catch (e) {
      debugPrint('Error fetching question groups: $e');
      AppSnackbar.error(context, AppHelper.translate('error_fetching_data').toSentenceCase());
    } finally {
      isLoading.value = false;
      bodyLoading.value = false;
      update();
    }
  }

  Future<void> updateDisplayItems() async {
    List<QuestionGroupModel> filteredItems = List.from(items);
    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().toLowerCase();
      filteredItems = filteredItems.where((item) {
        final title = item.title?.toLowerCase() ?? '';
        return title.contains(query);
      }).toList();
    }

    final startIndex = (currentPage.value - 1) * pageSize;
    final endIndex = startIndex + pageSize;
    final newItems = filteredItems.take(endIndex).skip(startIndex).toList();

    if (currentPage.value == 1) {
      displayItems.assignAll(newItems);
    } else {
      displayItems.addAll(newItems);
    }
    hasMorePages.value = endIndex < filteredItems.length;

    update();
  }

  Future<void> refreshData() async {
    currentPage.value = 1;
    items.clear();
    displayItems.clear();
    await getData();
  }

  void loadMore() {
    if (hasMorePages.value && !isLoading.value) {
      currentPage.value++;
      updateDisplayItems();
    }
  }

  Future<void> addData() async {
    if (isLoading.value || user?.id == null) return;

    isLoading.value = true;
    update();

    try {
      DocumentReference ref = dbRefs.questionGroupRef.doc();
      String authorId = user!.id!;
      List<String?> authorisedUsers = [authorId];

      QuestionGroupModel data = QuestionGroupModel(
        id: ref.id,
        authorId: authorId,
        authorisedUsers: authorisedUsers,
        title: titleController.text,
      );
      await ref.set(data.toFirestore(), SetOptions(merge: true));
      items.insert(0, data);
      await updateDisplayItems();
      titleController.clear();
    } catch (e) {
      debugPrint('Error adding question group: $e');
      AppSnackbar.error(context, AppHelper.translate('error_adding_group').toSentenceCase());
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> updateData({required QuestionGroupModel group}) async {
    if (isLoading.value || user?.id == null) return;

    isLoading.value = true;
    update();

    try {
      DocumentReference ref = dbRefs.questionGroupRef.doc(group.id);
      String authorId = group.authorId!;
      List<String?> authorisedUsers = {...group.authorisedUsers, authorId}.toList();

      QuestionGroupModel data = QuestionGroupModel(
        id: group.id,
        authorId: authorId,
        authorisedUsers: authorisedUsers,
        title: titleController.text,
        createdAt: group.createdAt,
      );
      await ref.set(data.toFirestore(), SetOptions(merge: true));
      final index = items.indexWhere((item) => item.id == group.id);
      if (index != -1) {
        items[index] = data;
      }
      await updateDisplayItems();
      titleController.clear();
    } catch (e) {
      debugPrint('Error updating question group: $e');
      AppSnackbar.error(context, AppHelper.translate('error_updating_group').toSentenceCase());
    } finally {
      isLoading.value = false;
      update();
    }
  }

  Future<void> deleteData(QuestionGroupModel group) async {
    isLoading.value = true;
    update();
    try {
      await dbRefs.questionGroupRef.doc(group.id).delete();
      items.removeWhere((item) => item.id == group.id);
      await updateDisplayItems();
    } catch (e) {
      debugPrint('Error deleting question group: $e');
      AppSnackbar.error(context, AppHelper.translate('error_deleting_group').toSentenceCase());
    } finally {
      isLoading.value = false;
      update();
    }
  }
}
