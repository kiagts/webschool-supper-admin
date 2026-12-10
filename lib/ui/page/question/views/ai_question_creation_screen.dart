// ai_question_creation_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/user_controller.dart';
import 'package:teraschool/model/question/question_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dropdown_search_field_widget.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import '../controllers/ai_question_creation_controller.dart';

class AiQuestionCreationScreen extends StatefulWidget {
  const AiQuestionCreationScreen({super.key});

  @override
  State<AiQuestionCreationScreen> createState() => _AiQuestionCreationScreenState();
}

class _AiQuestionCreationScreenState extends State<AiQuestionCreationScreen> {
  final controller = Get.put(AiQuestionCreationController());
  final user = Get.find<UserController>().userData.value;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15);
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void dispose() {
    Get.delete<AiQuestionCreationController>();
    super.dispose();
  }

  Widget _buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
      ),
    );
  }

  void _showGroupSelectorDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => const Center(child: LoadingAnimationWidget()),
    );

    final potentialParents = await controller.getAllPotentialParents();

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        constraints: BoxConstraints(maxWidth: 600, maxHeight: MediaQuery.of(context).size.height * 0.5),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Select Folder",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
        ),
        contentPadding: const EdgeInsets.only(top: 16, bottom: 8),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              InkWell(
                onTap: () {
                  controller.selectedQuestionGroup.value = null;
                  Navigator.pop(dialogCtx);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Row(
                    children: [
                      Icon(Remix.home_4_line, color: _primarySoft, size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Root (Home)",
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                          Text("Main directory", style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (potentialParents.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text("No folders available", style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                ),
              ...potentialParents.map(
                (node) => InkWell(
                  onTap: () {
                    controller.selectedQuestionGroup.value = node.group;
                    Navigator.pop(dialogCtx);
                  },
                  child: Padding(
                    padding: EdgeInsets.only(left: 24.0 + (node.depth * 20.0), right: 24, top: 12, bottom: 12),
                    child: Row(
                      children: [
                        if (node.depth > 0) ...[Icon(Remix.corner_down_right_line, color: Colors.grey.withValues(alpha: 0.5), size: 16), const SizedBox(width: 8)],
                        const Icon(Remix.folder_2_fill, color: Color(0xFFFFB020), size: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            node.group.title ?? 'Untitled',
                            style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: _bgScaffold,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Colors.black87),
          centerTitle: true,
          title: const Text(
            'AI QUESTION GENERATOR',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
          ),
        ),
        body: controller.isLoading.value
            ? const LoadingAnimationWidget()
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    physics: const BouncingScrollPhysics(),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 40),
                      padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 30 : 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10)),
                        ],
                        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                                child: Icon(Remix.ri_robot_2_line, color: _primarySoft, size: 20),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AI Generation Setup',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                    Text('Describe the topic and parameters for the AI.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          _buildLabel('Topic / Prompt*'),
                          FormBuilderTextField(
                            name: 'topic',
                            controller: controller.topicController,
                            maxLines: 4,
                            style: AppDecoration.inputTextStyle(context)!.copyWith(fontSize: 13),
                            decoration: AppDecoration.customInputDecoration(
                              context,
                              hintText: 'E.g., Create 5 multiple choice questions about basic algebra...',
                              bgColor: _inputBg,
                              borderRadius: 10,
                            ).copyWith(contentPadding: const EdgeInsets.all(14)),
                          ),
                          const SizedBox(height: 24),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel('Number of Questions: ${controller.numQuestions.value}'),
                                    Slider(
                                      value: controller.numQuestions.value.toDouble(),
                                      activeColor: _primarySoft,
                                      inactiveColor: _primarySoft.withValues(alpha: 0.2),
                                      min: 1,
                                      max: 10,
                                      divisions: 9,
                                      label: controller.numQuestions.value.toString(),
                                      onChanged: (value) => controller.numQuestions.value = value.round(),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: DropdownSearchFieldWidget<String>(
                                  labelText: 'Language',
                                  hintText: 'Select...',
                                  fillColor: _inputBg,
                                  selectedValue: controller.selectedLanguage.value,
                                  asyncItems: (p0) async => ['English', 'Indonesian'],
                                  itemAsString: (p0) => p0,
                                  onChanged: (item) => controller.setLanguage(item!),
                                  compareFn: (i, s) => i == s,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          _buildLabel('Target Folder*'),
                          InkWell(
                            onTap: () => _showGroupSelectorDialog(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              height: 45,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(color: _inputBg, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Obx(
                                      () => Text(
                                        controller.selectedQuestionGroup.value?.title ?? 'Select a folder...',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: controller.selectedQuestionGroup.value == null ? Colors.grey.shade400 : Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                  Icon(Remix.folder_2_line, size: 18, color: Colors.grey.shade500),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          _buildLabel('Question Types Included'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: QuestionType.values.where((type) => type != QuestionType.crossWord).map((type) {
                              final isSelected = controller.selectedQuestionTypes.contains(type);
                              return InkWell(
                                onTap: () => controller.toggleQuestionType(type),
                                borderRadius: BorderRadius.circular(20),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? _primarySoft : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: isSelected ? _primarySoft : Colors.grey.shade200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (isSelected) ...[
                                        const Icon(Remix.check_line, size: 14, color: Colors.white),
                                        const SizedBox(width: 4),
                                      ],
                                      Text(
                                        QuestionModel.questionTypeText(type) ?? '',
                                        style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: isSelected ? Colors.white : Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 32),

                          SizedBox(
                            width: double.infinity,
                            height: 45,
                            child: DynamicButton(
                              onTap: controller.isGenerating.value ? null : () => controller.generateQuestions(context),
                              backgroundColor: _primarySoft,
                              borderRadius: BorderRadius.circular(8),
                              builder: (_) => controller.isGenerating.value && controller.generatedQuestions.isEmpty
                                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'GENERATE QUESTIONS',
                                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Remix.magic_line, color: Colors.white, size: 16),
                                      ],
                                    ),
                            ),
                          ),

                          if (controller.isGenerating.value) ...[
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _primarySoft.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _primarySoft.withValues(alpha: 0.2)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          controller.generationStatus.value,
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primarySoft),
                                        ),
                                      ),
                                      Text(
                                        '${controller.progress.value} / ${controller.numQuestions.value}',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primarySoft),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      minHeight: 6,
                                      backgroundColor: Colors.white,
                                      valueColor: AlwaysStoppedAnimation<Color>(_primarySoft),
                                      value: controller.progress.value > 0 ? controller.progress.value / controller.numQuestions.value : null,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (controller.errorMessage.value.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Remix.error_warning_line, color: Colors.red.shade400, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      controller.errorMessage.value,
                                      style: TextStyle(color: Colors.red.shade700, fontSize: 12, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (controller.generatedQuestions.isNotEmpty) ...[
                            const SizedBox(height: 32),
                            Row(
                              children: [
                                Expanded(child: Divider(color: Colors.grey.shade200)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'PREVIEW GENERATED RESULTS',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey.shade400, letterSpacing: 1),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.grey.shade200)),
                              ],
                            ),
                            const SizedBox(height: 20),

                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.generatedQuestions.length,
                              itemBuilder: (context, index) {
                                final question = controller.generatedQuestions[index];
                                final contentData = question.questionContent!.first['data'];
                                final displayContent = contentData != null && contentData.isNotEmpty ? contentData : 'Generating...';

                                return Obx(() {
                                  final isCardGenerating = controller.questionGeneratingStatus[question.id]?.value == true;
                                  final isEditing = controller.editingQuestionIds.contains(question.id);

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: AnimatedOpacity(
                                      duration: const Duration(milliseconds: 300),
                                      opacity: isCardGenerating ? 0.6 : 1.0,
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: isEditing ? _primarySoft : Colors.grey.shade200, width: isEditing ? 1.5 : 1),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                  decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                                                  child: Text(
                                                    'Q${index + 1}',
                                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _primarySoft),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    isCardGenerating ? 'Drafting...' : (QuestionModel.questionTypeText(question.questionType) ?? ''),
                                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                                if (isCardGenerating) SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: _primarySoft)),
                                                if (!isCardGenerating)
                                                  InkWell(
                                                    onTap: () => controller.toggleEditMode(question.id),
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: Padding(
                                                      padding: const EdgeInsets.all(4),
                                                      child: Icon(isEditing ? Remix.check_line : Remix.edit_line, color: isEditing ? Colors.green : _primarySoft, size: 16),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),

                                            if (isEditing)
                                              TextField(
                                                controller: controller.contentControllers[question.id],
                                                maxLines: null,
                                                style: const TextStyle(fontSize: 13, color: Colors.black87),
                                                decoration: InputDecoration(
                                                  hintText: 'Question Content (Markdown & LaTeX)',
                                                  filled: true,
                                                  fillColor: _inputBg,
                                                  isDense: true,
                                                  contentPadding: const EdgeInsets.all(12),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                                ),
                                              )
                                            else
                                              MarkdownBody(
                                                data: displayContent,
                                                builders: {'latex': LatexElementBuilder()},
                                                extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                styleSheet: MarkdownStyleSheet(
                                                  p: TextStyle(fontSize: 13, color: isCardGenerating ? Colors.grey.shade400 : Colors.black87),
                                                ),
                                              ),

                                            if (!isCardGenerating && question.mcqOptions!.isNotEmpty) ...[
                                              const SizedBox(height: 16),
                                              _buildLabel('Options'),
                                              ...question.mcqOptions!.asMap().entries.map((entry) {
                                                int optIndex = entry.key;
                                                return Padding(
                                                  padding: const EdgeInsets.only(bottom: 8),
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: _inputBg,
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(color: Colors.transparent),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Obx(
                                                          () => Checkbox(
                                                            activeColor: _primarySoft,
                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                            value: controller.mcqBestAnswers[question.id]!.contains(entry.value.id),
                                                            onChanged: (value) {
                                                              if (value == null) return;
                                                              controller.updateMcqBestAnswer(question.id, entry.value.id!, value);
                                                            },
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: Padding(
                                                            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                                                            child: isEditing
                                                                ? TextField(
                                                                    controller: controller.optionControllers[question.id]![optIndex],
                                                                    maxLines: null,
                                                                    decoration: const InputDecoration(isDense: true, border: InputBorder.none, hintText: 'Option Text...'),
                                                                    style: const TextStyle(fontSize: 13),
                                                                  )
                                                                : MarkdownBody(
                                                                    data: entry.value.text ?? '',
                                                                    styleSheet: MarkdownStyleSheet(p: const TextStyle(fontSize: 13)),
                                                                    builders: {'latex': LatexElementBuilder()},
                                                                    extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                                  ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ],

                                            if (!isCardGenerating && question.subjectivePossibleAnswers!.isNotEmpty) ...[
                                              const SizedBox(height: 16),
                                              _buildLabel('Keywords'),
                                              Wrap(
                                                spacing: 6,
                                                children: question.subjectivePossibleAnswers!
                                                    .map(
                                                      (answer) => Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                                                        child: Text(
                                                          answer,
                                                          style: TextStyle(color: Colors.green.shade700, fontSize: 11, fontWeight: FontWeight.w600),
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                              ),
                                            ],

                                            const SizedBox(height: 16),

                                            if (isEditing)
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  SizedBox(
                                                    width: 80,
                                                    child: TextField(
                                                      controller: controller.markControllers[question.id]!,
                                                      decoration: InputDecoration(
                                                        hintText: 'Mark',
                                                        filled: true,
                                                        fillColor: _inputBg,
                                                        isDense: true,
                                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                                      ),
                                                      keyboardType: TextInputType.number,
                                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                                      style: const TextStyle(fontSize: 13),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: TextField(
                                                      controller: controller.explanationControllers[question.id]!,
                                                      maxLines: null,
                                                      decoration: InputDecoration(
                                                        hintText: 'Explanation (Markdown/LaTeX)',
                                                        filled: true,
                                                        fillColor: _inputBg,
                                                        isDense: true,
                                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                                      ),
                                                      style: const TextStyle(fontSize: 13),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else if (!isCardGenerating)
                                              Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Mark: ${question.mark ?? 1}',
                                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black87),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    MarkdownBody(
                                                      data: (question.explanation != null && question.explanation!.isNotEmpty) ? question.explanation! : '*No explanation provided*',
                                                      styleSheet: MarkdownStyleSheet(p: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                                      builders: {'latex': LatexElementBuilder()},
                                                      extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                });
                              },
                            ),

                            if (!controller.isGenerating.value) ...[
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 45,
                                child: DynamicButton(
                                  onTap: controller.isSaving.value ? null : () => controller.saveQuestions(context),
                                  backgroundColor: _primarySoft,
                                  borderRadius: BorderRadius.circular(8),
                                  builder: (_) => controller.isSaving.value
                                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                      : const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'CONFIRM & SAVE',
                                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                                            ),
                                            SizedBox(width: 8),
                                            Icon(Remix.check_double_line, color: Colors.white, size: 16),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
