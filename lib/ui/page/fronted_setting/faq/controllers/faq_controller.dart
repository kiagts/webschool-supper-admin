// faq_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/faq/faq_model.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class FAQController extends GetxController {
  final BuildContext context;
  FAQController({required this.context});

  // Form
  final formKey = GlobalKey<FormBuilderState>();
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Text Controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  // QA List
  final qaList = <QAModel>[].obs;
  final List<TextEditingController> questionControllers = [];
  final List<TextEditingController> answerControllers = [];

  @override
  void onReady() async {
    super.onReady();
    await _loadExistingFAQ();
  }

  Future<void> _loadExistingFAQ() async {
    try {
      final faq = await FAQModel.fromFirestore();
      if (faq != null) {
        titleController.text = faq.title ?? '';
        descriptionController.text = faq.description ?? '';
        qaList.assignAll(faq.qaList ?? []);
        _initQAControllers();
      } else {
        _initDefault();
      }
    } catch (e) {
      debugPrint('Load FAQ error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _initDefault() {
    qaList.add(QAModel(question: '', answer: ''));
    _initQAControllers();
  }

  void _initQAControllers() {
    questionControllers.clear();
    answerControllers.clear();

    for (var qa in qaList) {
      questionControllers.add(TextEditingController(text: qa.question ?? ''));
      answerControllers.add(TextEditingController(text: qa.answer ?? ''));
    }
  }

  void addQA() {
    qaList.add(QAModel(question: '', answer: ''));
    questionControllers.add(TextEditingController());
    answerControllers.add(TextEditingController());
  }

  void removeQA(int index) {
    if (qaList.length <= 1) {
      AppSnackbar.error(context, AppHelper.translate('at_least_one_qa_required'));
      return;
    }
    questionControllers[index].dispose();
    answerControllers[index].dispose();

    qaList.removeAt(index);
    questionControllers.removeAt(index);
    answerControllers.removeAt(index);
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    if (isSaving.value) return;

    isSaving.value = true;

    try {
      // Build QA list from controllers
      final updatedQA = <QAModel>[];
      for (int i = 0; i < qaList.length; i++) {
        updatedQA.add(
          QAModel(
            question: questionControllers[i].text.trim(),
            answer: answerControllers[i].text.trim(),
          ),
        );
      }

      final now = Timestamp.now();
      final model = FAQModel(
        createdDate: await _getExistingCreatedDate() ?? now,
        updatedDate: now,
        title: titleController.text.trim(),
        description: descriptionController.text.trim().isEmpty ? null : descriptionController.text.trim(),
        qaList: updatedQA,
      );

      await FAQModel.faqDoc().set(
        model.toMap()..['updated_date'] = FieldValue.serverTimestamp(),
        SetOptions(merge: true),
      );

      AppSnackbar.success(context, AppHelper.translate('faq_saved_successfully'));
    } catch (e) {
      debugPrint('Save FAQ error: $e');
      AppSnackbar.error(context, AppHelper.translate('error_saving_settings'));
    } finally {
      isSaving.value = false;
    }
  }

  // Keep original createdDate when updating
  Future<Timestamp?> _getExistingCreatedDate() async {
    final doc = await FAQModel.faqDoc().get();
    return doc.exists ? doc['created_date'] as Timestamp? : null;
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    for (var c in questionControllers) {
      c.dispose();
    }
    for (var c in answerControllers) {
      c.dispose();
    }
    super.onClose();
  }
}
