// question_form_screen.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:get/get.dart';
import 'package:teraschool/widget/custom_tag_editor.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

// --- TAMBAHAN IMPORT UNTUK MARKDOWN LATEX ---
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:teraschool/controller/user_controller.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/question/question_model.dart';
import 'package:teraschool/model/user/user_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/app_bottomshet.dart';
import 'package:teraschool/widget/app_snackbar.dart';
import 'package:teraschool/widget/dropdown_search_field_widget.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:word_search_safety/word_search_safety.dart';

import '../components/question_text_area.dart';
import '../controllers/question_form_controller.dart';

class QuestionFormScreen extends StatefulWidget {
  final QuestionModel? question;
  const QuestionFormScreen({super.key, this.question});

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  late String tag;
  late QuestionFormController formController;
  UserModel? get user => Get.find<UserController>().userData.value;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15);
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void initState() {
    tag = widget.question == null ? 'add_question' : widget.question!.id;
    formController = Get.put(
      QuestionFormController(question: widget.question, context: context),
      tag: tag,
    );
    super.initState();
  }

  @override
  void dispose() {
    Get.delete<QuestionFormController>(tag: tag);
    super.dispose();
  }

  // Desain Label Standar Futuristic
  Widget _buildLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
      ),
    );
  }

  // Desain Input Compact 45px FormBuilder
  Widget _futuristicFormBuilderField({
    required String name,
    required String title,
    required TextEditingController controller,
    TextInputType? type,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(title),
        SizedBox(
          height: maxLines == 1 ? 45 : null,
          child: FormBuilderTextField(
            name: name,
            controller: controller,
            keyboardType: type,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            style: AppDecoration.inputTextStyle(context),
            decoration: AppDecoration.customInputDecoration(
              context,
              hintText: 'Enter $title...',
              borderRadius: 8,
              bgColor: _inputBg,
            ).copyWith(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
          ),
        ),
      ],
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
          title: Text(
            widget.question == null ? 'CREATE QUESTION' : 'EDIT QUESTION',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
          ),
        ),
        body: Align(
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
                    // === HEADER FORM ===
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Remix.quill_pen_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Question Content',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text('Define the details, tags, and structure of your question.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // === TEXT AREA ===
                    _buildLabel('Question Prompt*'),
                    QuestionTextArea(
                      controller: formController,
                      hintText: AppHelper.translate('question_content'),
                    ),
                    const SizedBox(height: 24),

                    // === GENERAL CONFIG ===
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _groupField()),
                        const SizedBox(width: 16),
                        Expanded(child: _typeField()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _futuristicFormBuilderField(
                            name: 'mark',
                            title: 'Mark/Points',
                            controller: formController.mark,
                            type: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _futuristicFormBuilderField(
                            name: 'timer',
                            title: 'Timer (Seconds)',
                            controller: formController.timer,
                            type: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // === DYNAMIC FIELDS BASED ON TYPE ===
                    if (formController.questionType.value == QuestionType.mcqMultipleAnswer || formController.questionType.value == QuestionType.mcqSingleAnswer) mcqOptionField(),
                    if (formController.questionType.value == QuestionType.crossWord) crossWordField(),
                    if (formController.questionType.value == QuestionType.subjective) subjectiveField(),

                    const SizedBox(height: 24),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 24),

                    // === EXPLANATION ===
                    _explanationField(),

                    const SizedBox(height: 40),

                    // === ACTION BUTTON ===
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: DynamicButton(
                        onTap: formController.isLoading.value ? null : () => formController.saveData(context),
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        isLoading: formController.isLoading.value,
                        builder: (isHovered) {
                          return const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SAVE QUESTION',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                              ),
                              SizedBox(width: 8),
                              Icon(Remix.check_double_line, color: Colors.white, size: 16),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _groupField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Folder Group*'),
        InkWell(
          onTap: () => _showGroupSelectorDialog(context),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _inputBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.transparent),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Obx(
                    () => Text(
                      formController.questionGroup.value?.title ?? 'Select a folder...',
                      style: TextStyle(
                        fontSize: 13,
                        color: formController.questionGroup.value == null ? Colors.grey.shade400 : Colors.black87,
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
      ],
    );
  }

  void _showGroupSelectorDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => const Center(child: LoadingAnimationWidget()),
    );

    final potentialParents = await formController.getAllPotentialParents();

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
                  formController.questionGroup.value = null;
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
                    formController.questionGroup.value = node.group;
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

  Widget _typeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Question Type*'),
        SizedBox(
          height: 45,
          child: DropdownSearchFieldWidget<QuestionType>(
            labelText: '',
            hintText: 'Select Type...',
            hideLabel: true,
            fillColor: _inputBg,
            selectedValue: formController.questionType.value,
            asyncItems: (filter) async => QuestionType.values.toList(),
            itemAsString: (QuestionType item) => QuestionModel.questionTypeText(item) ?? '',
            onChanged: (item) => formController.questionType.value = item,
            compareFn: (i, s) => i == s,
          ),
        ),
      ],
    );
  }

  Widget _mcqBestAnswerField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      InkWell(
        splashColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onTap: () => AppBottomSheet.show(context: context, child: bestAnswerSelect()),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: _inputBg, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  formController.mcqBestAnswer.isEmpty ? 'Select the correct option(s)...' : getMcqBestAnswerText(),
                  style: TextStyle(fontSize: 13, color: formController.mcqBestAnswer.isEmpty ? Colors.grey.shade400 : Colors.black87),
                ),
              ),
              Icon(Remix.arrow_down_s_line, size: 18, color: Colors.grey.shade500),
            ],
          ),
        ),
      ),
    ],
  );

  Widget mcqOptionField() => Obx(
    () => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MULTIPLE CHOICE OPTIONS',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...formController.mcqOptions.map((option) {
                int index = formController.mcqOptions.indexOf(option);
                final isEditing = formController.editingOptionId.value == option.id;
                final textCtrl = formController.mcqOptionsText[option.id]!;

                return Padding(
                  key: ValueKey(option.id),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          String.fromCharCode(65 + index),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: isEditing
                            ? FormBuilderTextField(
                                name: 'option_${option.id}',
                                controller: textCtrl,
                                maxLines: null,
                                decoration: AppDecoration.customInputDecoration(
                                  context,
                                  hintText: 'Option text (Markdown & LaTeX)',
                                  bgColor: Colors.white,
                                  borderRadius: 8,
                                ).copyWith(isDense: true, contentPadding: const EdgeInsets.all(12)),
                                style: AppDecoration.inputTextStyle(context),
                              )
                            : GestureDetector(
                                onTap: () => formController.toggleEditOption(option.id!),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(color: Colors.grey.shade200),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: MarkdownBody(
                                    data: textCtrl.text.isNotEmpty ? textCtrl.text : '*Empty Option. Tap to edit.*',
                                    builders: {'latex': LatexElementBuilder()},
                                    extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                    styleSheet: MarkdownStyleSheet(p: TextStyle(fontSize: 13, color: textCtrl.text.isEmpty ? Colors.grey : Colors.black87)),
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: isEditing ? 'Save Changes' : 'Edit Option',
                        icon: Icon(isEditing ? Remix.check_line : Remix.edit_line, color: isEditing ? Colors.green : _primarySoft, size: 20),
                        onPressed: () => formController.toggleEditOption(option.id!),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete Option',
                        onPressed: () {
                          formController.mcqOptionsText.remove(option.id);
                          formController.mcqOptions.removeAt(index);
                          formController.mcqBestAnswer.remove(option.id);
                        },
                        icon: Icon(Remix.delete_bin_line, color: Colors.red.shade300, size: 20),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 35,
            child: DynamicButton(
              onTap: () {
                String id = AppHelper.generateRandomString(10);
                formController.mcqOptionsText[id] = TextEditingController();
                formController.mcqOptions.add(McqOptionModel(id: id, text: ''));
                formController.toggleEditOption(id);
              },
              backgroundColor: Colors.white,
              hoverColor: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              builder: (isHovered) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Remix.add_line, color: _primarySoft, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    formController.mcqOptionsText.isEmpty ? 'Add Option' : 'Add More Options',
                    style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          if (formController.mcqOptions.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildLabel('Select Best Answer(s)'),
            _mcqBestAnswerField(),
          ],
        ],
      ),
    ),
  );

  Widget crossWordField() => Obx(
    () => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CROSSWORD CONFIGURATION',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Grid Size: ${formController.crossWordGrid.value.toInt()}x${formController.crossWordGrid.value.toInt()}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Text('Max letters: ${formController.crossWordGrid.value.toInt()}', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
          Slider(
            value: formController.crossWordGrid.value,
            activeColor: _primarySoft,
            inactiveColor: _primarySoft.withValues(alpha: 0.2),
            onChanged: (value) => formController.crossWordGrid.value = value,
            divisions: 15,
            min: 5,
            max: 20,
          ),
          Text(
            'Adjust grid size to match the longest word in your answers.',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Puzzle Variations', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: ToggleButtons(
                  isSelected: List.generate(4, (index) => formController.numVariations.value == index + 1),
                  onPressed: (index) => formController.numVariations.value = index + 1,
                  borderRadius: BorderRadius.circular(8),
                  selectedColor: Colors.white,
                  fillColor: _primarySoft,
                  color: Colors.grey.shade600,
                  constraints: const BoxConstraints(minWidth: 40, minHeight: 36),
                  children: const [
                    Text('1', style: TextStyle(fontSize: 13)),
                    Text('2', style: TextStyle(fontSize: 13)),
                    Text('3', style: TextStyle(fontSize: 13)),
                    Text('4', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildLabel('Crossword Answers (comma separated)'),
          CustomTagEditor(
            initialTags: formController.crossWordAnswer.toList(),
            controller: formController.crossWordAnswerController,
            delimiters: const [',', ' '],
            maxTags: 100,
            textStyle: const TextStyle(fontSize: 13),
            inputDecoration: InputDecoration(
              hintText: 'Type word & press enter...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _primarySoft.withValues(alpha: 0.5)),
              ),
            ),
            onBeforeAdd: (newValue) {
              final maxGrid = formController.crossWordGrid.value.toInt();
              if (newValue.length > maxGrid) {
                AppSnackbar.error(context, "Word '$newValue' is too long for grid size $maxGrid");
                return false;
              }
              if (formController.crossWordAnswer.contains(newValue)) {
                AppSnackbar.error(context, "Word already added");
                return false;
              }
              return true;
            },
            onChanged: (tags) => formController.crossWordAnswer.assignAll(tags),
            tagBuilder: (context, index, tag, onDelete) => Container(
              decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tag,
                    style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: onDelete,
                    child: Icon(Remix.close_circle_fill, size: 16, color: _primarySoft.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          if (formController.crossWordAnswer.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Grid Previews",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                if (!formController.isGenerating.value)
                  InkWell(
                    onTap: () => formController.resetAndRegenerate(),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        children: [
                          Icon(Remix.refresh_line, size: 14, color: _primarySoft),
                          const SizedBox(width: 6),
                          Text(
                            'Regenerate',
                            style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (formController.isGenerating.value)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: _primarySoft),
                ),
              ),
            if (!formController.isGenerating.value && formController.previewGrids.isNotEmpty) ...[
              LayoutBuilder(
                builder: (context, constraints) {
                  final bool isMobile = ResponsiveBuilder.isMobile(context) || constraints.maxWidth < 600;
                  final double spacing = 16.0;
                  final double itemWidth = isMobile ? constraints.maxWidth : (constraints.maxWidth - spacing) / 2;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: List.generate(formController.previewGrids.length, (index) {
                      return SizedBox(
                        width: itemWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Variation ${index + 1}",
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            _buildSinglePreviewGrid(index, itemWidth),
                          ],
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ],
        ],
      ),
    ),
  );

  Widget _buildSinglePreviewGrid(int index, double width) {
    if (index >= formController.previewGrids.length) return const SizedBox();
    if (index >= formController.notFoundWordsList.length) return const SizedBox();

    var currentGrid = formController.previewGrids[index];
    List<String> missing = formController.notFoundWordsList[index];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (missing.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "⚠️ Missing words:",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: missing
                        .map(
                          (word) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                            child: Text(word, style: const TextStyle(fontSize: 10, color: Colors.black87)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          if (currentGrid.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text("Could not generate.", style: TextStyle(color: Colors.red, fontSize: 12)),
            )
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                double gridSize = constraints.maxWidth;
                int numBoxPerRow = formController.crossWordGrid.value.toInt();
                final double space = gridSize / numBoxPerRow;
                final Offset spacing = Offset(space, space);

                return SizedBox(
                  width: gridSize,
                  height: gridSize,
                  child: Container(
                    decoration: const BoxDecoration(color: Colors.white),
                    child: CustomPaint(
                      painter: CrosswordPreviewPainter(
                        letters: currentGrid,
                        solvedLocations: formController.solvedLocationsList[index],
                        spacing: spacing,
                        textStyle: TextStyle(fontSize: (space * 0.6).clamp(10, 20), fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      size: Size(gridSize, gridSize),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget subjectiveField() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFAFA),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade100),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SUBJECTIVE CONFIGURATION',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 20),

        // Custom Switch for Auto Validate
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Remix.robot_line, size: 18, color: _primarySoft),
                const SizedBox(width: 10),
                const Text(
                  'Enable Auto Validate (AI)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
              ],
            ),
            Obx(
              () => CupertinoSwitch(
                activeTrackColor: _primarySoft,
                value: formController.subjectiveAutoValidate.value,
                onChanged: (value) => formController.subjectiveAutoValidate.value = value,
              ),
            ),
          ],
        ),

        if (formController.subjectiveAutoValidate.value) ...[
          const SizedBox(height: 16),
          _buildLabel('Possible Answers (Keywords)'),
          CustomTagEditor(
            initialTags: formController.subjectiveAnswer.toList(),
            controller: formController.subjectiveAnswerController,
            delimiters: const [','],
            maxTags: 100,
            textStyle: const TextStyle(fontSize: 13),
            inputDecoration: InputDecoration(
              hintText: 'Enter keyword & press comma...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _primarySoft.withValues(alpha: 0.5)),
              ),
            ),
            onChanged: (tags) => formController.subjectiveAnswer.assignAll(tags),
            tagBuilder: (context, index, tag, onDelete) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tag,
                    style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: onDelete,
                    child: Icon(Remix.close_circle_fill, size: 16, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 20),
        Divider(color: Colors.grey.shade200, height: 1),
        const SizedBox(height: 20),

        // Custom Switch for Allow File Upload
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Remix.file_upload_line, size: 18, color: Colors.teal),
                const SizedBox(width: 10),
                const Text(
                  'Allow File Uploads',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
              ],
            ),
            Obx(
              () => CupertinoSwitch(
                activeTrackColor: Colors.teal,
                value: formController.subjectiveAllowFileUpload.value,
                onChanged: (value) => formController.subjectiveAllowFileUpload.value = value,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _explanationField() {
    return Obx(() {
      final isEditing = formController.isEditingExplanation.value;
      final text = formController.explanation.text;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildLabel('Answer Explanation'),
              InkWell(
                onTap: () => formController.toggleEditExplanation(),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Icon(isEditing ? Remix.check_line : Remix.edit_line, color: isEditing ? Colors.green : _primarySoft, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        isEditing ? 'Save Edit' : 'Edit',
                        style: TextStyle(color: isEditing ? Colors.green : _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (isEditing)
            FormBuilderTextField(
              name: 'explanation',
              controller: formController.explanation,
              maxLines: null,
              style: AppDecoration.inputTextStyle(context),
              decoration: AppDecoration.customInputDecoration(
                context,
                hintText: 'Provide a detailed explanation (Markdown & LaTeX support)...',
                bgColor: _inputBg,
                borderRadius: 8,
              ).copyWith(contentPadding: const EdgeInsets.all(14)),
            )
          else
            GestureDetector(
              onTap: () => formController.toggleEditExplanation(),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _inputBg,
                  border: Border.all(color: Colors.transparent),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: MarkdownBody(
                  data: text.isNotEmpty ? text : '*No explanation provided. Tap here to add one.*',
                  builders: {'latex': LatexElementBuilder()},
                  extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                  styleSheet: MarkdownStyleSheet(p: TextStyle(fontSize: 13, color: text.isEmpty ? Colors.grey.shade400 : Colors.black87)),
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget bestAnswerSelect() => Obx(
    () => SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select Best Answer(s)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...formController.mcqOptions.map((element) {
              if (formController.mcqOptionsText[element.id]?.text == '') return const SizedBox();
              final isSelected = formController.mcqBestAnswer.contains(element.id);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected ? _primarySoft.withValues(alpha: 0.05) : Colors.white,
                  border: Border.all(color: isSelected ? _primarySoft.withValues(alpha: 0.5) : Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: _primarySoft,
                  title: MarkdownBody(
                    data: formController.mcqOptionsText[element.id]?.text ?? '',
                    styleSheet: MarkdownStyleSheet(p: TextStyle(fontSize: 13, color: isSelected ? Colors.black87 : Colors.grey.shade700)),
                    builders: {'latex': LatexElementBuilder()},
                    extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                  ),
                  value: isSelected,
                  selected: isSelected,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  onChanged: (value) {
                    if (formController.questionType.value == null) return;
                    if (formController.questionType.value == QuestionType.mcqMultipleAnswer) {
                      if (value == true && !formController.mcqBestAnswer.contains(element.id)) {
                        formController.mcqBestAnswer.add(element.id ?? 'xxx');
                      }
                      if (value == false && formController.mcqBestAnswer.contains(element.id)) {
                        formController.mcqBestAnswer.remove(element.id);
                      }
                    }
                    if (formController.questionType.value == QuestionType.mcqSingleAnswer) {
                      formController.mcqBestAnswer.value = [element.id ?? ''];
                    }
                  },
                ),
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
  );

  String getMcqBestAnswerText() {
    List<String> bestAnswerText = [];
    bestAnswerText = formController.mcqBestAnswer.map((answer) => 'Option #${formController.mcqOptions.indexWhere((option) => option.id == answer) + 1}').toList();
    bestAnswerText.sort((a, b) => a.compareTo(b));
    return bestAnswerText.join(', ');
  }
}

class CrosswordPreviewPainter extends CustomPainter {
  final List<List<String>> letters;
  final List<WSLocation> solvedLocations;
  final Offset spacing;
  final TextStyle? textStyle;

  CrosswordPreviewPainter({
    required this.letters,
    required this.solvedLocations,
    required this.spacing,
    this.textStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final paintHighlight = Paint()
      ..color = const Color(0xFF5B8DEF).withValues(alpha: 0.3)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = spacing.dx * 0.6;

    for (var location in solvedLocations) {
      int startX = location.x;
      int startY = location.y;
      int endX = startX;
      int endY = startY;
      int length = location.overlap - 1;

      switch (location.orientation) {
        case WSOrientation.horizontal:
          endX += length;
          break;
        case WSOrientation.horizontalBack:
          endX -= length;
          break;
        case WSOrientation.vertical:
          endY += length;
          break;
        case WSOrientation.verticalUp:
          endY -= length;
          break;
        case WSOrientation.diagonal:
          endX += length;
          endY += length;
          break;
        case WSOrientation.diagonalUp:
          endX += length;
          endY -= length;
          break;
        case WSOrientation.diagonalBack:
          endX -= length;
          endY += length;
          break;
        case WSOrientation.diagonalUpBack:
          endX -= length;
          endY -= length;
          break;
      }

      final p1 = Offset((startX * spacing.dx) + (spacing.dx / 2), (startY * spacing.dy) + (spacing.dy / 2));
      final p2 = Offset((endX * spacing.dx) + (spacing.dx / 2), (endY * spacing.dy) + (spacing.dy / 2));

      canvas.drawLine(p1, p2, paintHighlight);
    }

    for (int y = 0; y < letters.length; y++) {
      for (int x = 0; x < letters[y].length; x++) {
        final rect = Rect.fromLTWH(x * spacing.dx, y * spacing.dy, spacing.dx, spacing.dy);
        canvas.drawRect(rect, paintLine);

        String char = letters[y][x];
        if (char.isNotEmpty) {
          final textSpan = TextSpan(
            text: char.toUpperCase(),
            style: textStyle ?? const TextStyle(fontSize: 16),
          );
          final textPainter = TextPainter(
            text: textSpan,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();

          final offset = Offset(
            rect.left + (rect.width - textPainter.width) / 2,
            rect.top + (rect.height - textPainter.height) / 2,
          );
          textPainter.paint(canvas, offset);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
