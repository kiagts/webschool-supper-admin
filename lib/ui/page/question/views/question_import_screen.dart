// question_import_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/user_controller.dart';
import 'package:teraschool/model/question/question_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/question_import_controller.dart';

class QuestionImportScreen extends StatefulWidget {
  const QuestionImportScreen({super.key});

  @override
  State<QuestionImportScreen> createState() => _QuestionImportScreenState();
}

class _QuestionImportScreenState extends State<QuestionImportScreen> {
  final controller = Get.put(QuestionImportController());
  final user = Get.find<UserController>().userData.value;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withOpacity(0.15);
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void dispose() {
    Get.delete<QuestionImportController>();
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
        backgroundColor: Colors.white,
        constraints: BoxConstraints(maxWidth: 600, maxHeight: MediaQuery.of(context).size.height * 0.5),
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
                        if (node.depth > 0) ...[Icon(Remix.corner_down_right_line, color: Colors.grey.withOpacity(0.5), size: 16), const SizedBox(width: 8)],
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
            'IMPORT QUESTIONS',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
          ),
          actions: [
            if (controller.importedQuestions.isNotEmpty)
              IconButton(
                icon: const Icon(Remix.delete_bin_4_line, color: Colors.red, size: 20),
                tooltip: 'Clear Import',
                onPressed: () => controller.clearSelection(),
              ),
            const SizedBox(width: 8),
          ],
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
                        border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                child: Icon(Remix.upload_cloud_2_line, color: _primarySoft, size: 20),
                              ),
                              const SizedBox(width: 14),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Import Configuration',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                    Text('Upload Excel or paste CSV to bulk import questions.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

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

                          if (controller.importedQuestions.isEmpty) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                border: Border.all(color: _primarySoft.withOpacity(0.3), width: 1.5),
                                borderRadius: BorderRadius.circular(16),
                                color: _primarySoft.withOpacity(0.03),
                              ),
                              child: Column(
                                children: [
                                  Icon(Remix.file_excel_2_line, size: 48, color: _primarySoft),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Upload Excel Format (.xlsx)',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Pro Tip: Use Markdown inside cells for styling! (e.g., **bold**, *italic*)\nAlt+Enter handles newlines perfectly.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.green.shade600, fontSize: 12, fontWeight: FontWeight.w500, height: 1.5),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'MCQ Answers: Enter option numbers (e.g., 1 or 1|3)\nSubjective Answers: Enter possible tags (e.g., math|science)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11, height: 1.5),
                                  ),
                                  const SizedBox(height: 24),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      InkWell(
                                        onTap: () => controller.downloadTemplate(context),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          height: 42,
                                          padding: const EdgeInsets.symmetric(horizontal: 20),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(color: _primarySoft.withOpacity(0.3)),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Remix.download_cloud_2_line, size: 16, color: _primarySoft),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Download Template',
                                                style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 42,
                                        child: DynamicButton(
                                          onTap: () => controller.pickExcelFile(context),
                                          backgroundColor: _primarySoft,
                                          borderRadius: BorderRadius.circular(8),
                                          padding: const EdgeInsets.symmetric(horizontal: 24),
                                          builder: (_) => const Text(
                                            'Select File',
                                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),
                            Row(
                              children: [
                                Expanded(child: Divider(color: Colors.grey.shade200)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    'OR PASTE CSV / ARRAY',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.grey.shade400, letterSpacing: 1),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.grey.shade200)),
                              ],
                            ),
                            const SizedBox(height: 20),

                            TextField(
                              controller: controller.csvTextController,
                              maxLines: 8,
                              style: AppDecoration.inputTextStyle(context)!.copyWith(fontSize: 13),
                              decoration: AppDecoration.customInputDecoration(
                                context,
                                hintText: 'Paste comma-separated or tab-separated values here...\n\nFormat: Type, Content, Mark, Timer, Opt1, Opt2, Opt3, Opt4, Opt5, Opt6, Answers, Explanation',
                                bgColor: _inputBg,
                                borderRadius: 12,
                              ).copyWith(contentPadding: const EdgeInsets.all(16)),
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                height: 42,
                                child: DynamicButton(
                                  onTap: () => controller.processCsvInput(context),
                                  backgroundColor: Colors.white,
                                  hoverColor: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  padding: const EdgeInsets.symmetric(horizontal: 24),
                                  builder: (_) => Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Remix.settings_4_line, size: 16, color: _primarySoft),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Process Text',
                                        style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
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

                          if (controller.importedQuestions.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Preview Imported Questions',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                            ),
                            const SizedBox(height: 12),

                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: controller.importedQuestions.length,
                              itemBuilder: (context, index) {
                                final q = controller.importedQuestions[index];
                                String rawText = "Content Error";
                                if (q.questionContent != null && q.questionContent!.isNotEmpty) {
                                  rawText = q.questionContent!.first['data'] as String;
                                }

                                final isMultiple = q.questionType == QuestionType.mcqMultipleAnswer;

                                return Obx(
                                  () {
                                    final isEditingContent = controller.editingContentIndex.value == index;
                                    final isEditingExplanation = controller.editingExplanationIndex.value == index;

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: (isEditingContent || isEditingExplanation) ? _primarySoft : Colors.grey.shade200,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(color: isMultiple ? Colors.orange.withOpacity(0.1) : _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                                                    child: Text(
                                                      QuestionModel.questionTypeText(q.questionType) ?? 'Unknown',
                                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isMultiple ? Colors.orange.shade800 : _primarySoft),
                                                    ),
                                                  ),
                                                  if (isMultiple) ...[
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                      decoration: BoxDecoration(
                                                        color: Colors.orange.shade50,
                                                        borderRadius: BorderRadius.circular(6),
                                                        border: Border.all(color: Colors.orange.shade200),
                                                      ),
                                                      child: Text(
                                                        '${q.mcqAnswers?.length ?? 0} Answers',
                                                        style: TextStyle(fontSize: 10, color: Colors.orange.shade900, fontWeight: FontWeight.w600),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              Text(
                                                'Mark: ${q.mark} | Timer: ${q.timer}s',
                                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),

                                          // --- 1. EDITING SECTION FOR QUESTION CONTENT ---
                                          if (isEditingContent && controller.activeQuillController != null)
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(color: Colors.grey.shade200),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  SingleChildScrollView(
                                                    scrollDirection: Axis.horizontal,
                                                    child: quill.QuillSimpleToolbar(
                                                      controller: controller.activeQuillController!,
                                                      config: const quill.QuillSimpleToolbarConfig(
                                                        showFontFamily: false,
                                                        showFontSize: false,
                                                        showColorButton: false,
                                                        showBackgroundColorButton: false,
                                                        showSearchButton: false,
                                                        showRedo: false,
                                                        showUndo: false,
                                                      ),
                                                    ),
                                                  ),
                                                  Divider(height: 1, color: Colors.grey.shade200),
                                                  Container(
                                                    height: 200,
                                                    padding: const EdgeInsets.all(12),
                                                    child: quill.QuillEditor(
                                                      controller: controller.activeQuillController!,
                                                      focusNode: FocusNode(),
                                                      scrollController: ScrollController(),
                                                      config: quill.QuillEditorConfig(
                                                        autoFocus: true,
                                                        padding: EdgeInsets.zero,
                                                        customStyles: quill.DefaultStyles(
                                                          paragraph: quill.DefaultTextBlockStyle(
                                                            const TextStyle(fontSize: 13, color: Colors.black87),
                                                            const quill.HorizontalSpacing(0, 0),
                                                            const quill.VerticalSpacing(8, 0),
                                                            const quill.VerticalSpacing(0, 0),
                                                            null,
                                                          ),
                                                        ),
                                                        maxHeight: 300,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey.shade50,
                                                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                                                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        TextButton(
                                                          onPressed: controller.cancelEditingContent,
                                                          child: Text('Cancel', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        ElevatedButton(
                                                          onPressed: controller.saveEditingContent,
                                                          style: ElevatedButton.styleFrom(
                                                            backgroundColor: _primarySoft,
                                                            elevation: 0,
                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                            padding: const EdgeInsets.symmetric(horizontal: 16),
                                                          ),
                                                          child: const Text(
                                                            'Save',
                                                            style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          else
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: MarkdownBody(
                                                    data: rawText.trim(),
                                                    styleSheet: MarkdownStyleSheet(p: const TextStyle(fontSize: 13, color: Colors.black87)),
                                                    builders: {'latex': LatexElementBuilder()},
                                                    extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                  ),
                                                ),
                                                IconButton(
                                                  icon: Icon(Remix.edit_line, color: Colors.grey.shade400, size: 18),
                                                  tooltip: 'Edit Question',
                                                  splashRadius: 20,
                                                  onPressed: () => controller.startEditingContent(index),
                                                ),
                                              ],
                                            ),

                                          const SizedBox(height: 12),

                                          if (q.mcqOptions != null && q.mcqOptions!.isNotEmpty)
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.stretch,
                                              children: q.mcqOptions!.asMap().entries.map((entry) {
                                                int idx = entry.key;
                                                var opt = entry.value;
                                                bool isCorrect = q.mcqAnswers?.contains(opt.id) ?? false;
                                                String letter = String.fromCharCode(65 + idx);

                                                return InkWell(
                                                  onTap: () => controller.toggleMcqAnswer(index, opt.id!),
                                                  borderRadius: BorderRadius.circular(8),
                                                  child: Container(
                                                    margin: const EdgeInsets.only(bottom: 8),
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                    decoration: BoxDecoration(
                                                      color: isCorrect ? Colors.green.withOpacity(0.05) : _inputBg,
                                                      border: Border.all(color: isCorrect ? Colors.green.withOpacity(0.3) : Colors.transparent),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          '$letter.',
                                                          style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? Colors.green.shade700 : Colors.grey.shade500, fontSize: 13),
                                                        ),
                                                        const SizedBox(width: 10),
                                                        Expanded(
                                                          child: MarkdownBody(
                                                            data: opt.text ?? '',
                                                            styleSheet: MarkdownStyleSheet(p: TextStyle(color: isCorrect ? Colors.green.shade900 : Colors.black87, fontSize: 13)),
                                                            builders: {'latex': LatexElementBuilder()},
                                                            extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                          ),
                                                        ),
                                                        if (isCorrect) ...[
                                                          const SizedBox(width: 8),
                                                          Icon(Remix.check_line, color: Colors.green.shade600, size: 16),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),

                                          if (q.questionType == QuestionType.subjective)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                                              child: Text(
                                                'Keywords: ${q.subjectivePossibleAnswers!.join(', ')}',
                                                style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                            ),

                                          // --- 2. EDITING SECTION FOR EXPLANATION ---
                                          const SizedBox(height: 14),
                                          if (isEditingExplanation)
                                            Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(color: Colors.grey.shade200),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Column(
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                    child: TextField(
                                                      controller: controller.editExplanationController,
                                                      maxLines: 4,
                                                      style: const TextStyle(fontSize: 13, color: Colors.black87),
                                                      decoration: InputDecoration(
                                                        labelText: 'Explanation (Markdown / LaTeX)',
                                                        labelStyle: TextStyle(color: Colors.grey.shade500),
                                                        border: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
                                                        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
                                                        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: _primarySoft)),
                                                        isDense: true,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey.shade50,
                                                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                                                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.end,
                                                      children: [
                                                        TextButton(
                                                          onPressed: controller.cancelEditingExplanation,
                                                          child: Text('Cancel', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                                        ),
                                                        const SizedBox(width: 8),
                                                        ElevatedButton(
                                                          onPressed: controller.saveEditingExplanation,
                                                          style: ElevatedButton.styleFrom(
                                                            backgroundColor: _primarySoft,
                                                            elevation: 0,
                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                                            padding: const EdgeInsets.symmetric(horizontal: 16),
                                                          ),
                                                          child: const Text(
                                                            'Save',
                                                            style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          else
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    const Text(
                                                      'Explanation:',
                                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                                                    ),
                                                    if (q.explanation != null && q.explanation!.trim().isNotEmpty)
                                                      IconButton(
                                                        icon: Icon(Remix.edit_line, color: _primarySoft, size: 18),
                                                        tooltip: 'Edit Explanation',
                                                        padding: EdgeInsets.zero,
                                                        constraints: const BoxConstraints(),
                                                        onPressed: () => controller.startEditingExplanation(index),
                                                      ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                if (q.explanation != null && q.explanation!.trim().isNotEmpty)
                                                  Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.all(12),
                                                    decoration: BoxDecoration(
                                                      color: _primarySoft.withOpacity(0.05),
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(color: _primarySoft.withOpacity(0.2)),
                                                    ),
                                                    child: MarkdownBody(
                                                      data: q.explanation!.trim(),
                                                      styleSheet: MarkdownStyleSheet(p: const TextStyle(fontSize: 13, height: 1.4, color: Colors.black87)),
                                                      builders: {'latex': LatexElementBuilder()},
                                                      extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                                    ),
                                                  )
                                                else
                                                  InkWell(
                                                    onTap: () => controller.startEditingExplanation(index),
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Container(
                                                      width: double.infinity,
                                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                                      decoration: BoxDecoration(
                                                        color: Colors.transparent,
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                                                      ),
                                                      child: Center(
                                                        child: Row(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            Icon(Remix.add_line, size: 16, color: _primarySoft),
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              'Add Explanation',
                                                              style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),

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
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
