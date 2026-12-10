// article_form_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/custom_tag_editor.dart';
import 'package:teraschool/widget/custom_text_area.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/article_form_controller.dart';

class ArticleFormScreen extends StatefulWidget {
  final String? articleId;
  const ArticleFormScreen({super.key, this.articleId});

  @override
  State<ArticleFormScreen> createState() => _ArticleFormScreenState();
}

class _ArticleFormScreenState extends State<ArticleFormScreen> {
  late ArticleFormController formController;
  final FocusNode _tagsFocusNode = FocusNode();

  // === CLEAN FUTURISTIC PASTEL PALETTE ===
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withOpacity(0.15);

  @override
  void initState() {
    super.initState();
    formController = Get.put(
      ArticleFormController(articleId: widget.articleId, context: context),
      tag: widget.articleId ?? 'new_article',
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      formController.titleController.dispose();
      _tagsFocusNode.dispose();
      Get.delete<ArticleFormController>(tag: widget.articleId ?? 'new_article');
    });
    super.dispose();
  }

  // === WIDGET: FUTURISTIC INPUT FIELD ===
  Widget _futuristicInputField({
    required String title,
    required TextEditingController ctrl,
    IconData? prefixIcon,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hintText ?? 'Enter ${title.toLowerCase()}...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.grey.shade400, size: 18) : null,
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
        title: Text(
          AppHelper.translate(widget.articleId == null ? 'add_article' : 'edit_article').toUpperCase(),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Obx(
        () => formController.firstLoading.value
            ? const LoadingAnimationWidget()
            : Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900), // Ruang yang cukup lebar untuk editor teks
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
                          // === HEADER FORM ===
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                child: Icon(Remix.article_line, color: _primarySoft, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Article Details',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                    Text(
                                      'Draft and configure your news or blog content.',
                                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),

                          // === TITLE INPUT ===
                          _futuristicInputField(
                            title: AppHelper.translate('title').toTitleCase(),
                            ctrl: formController.titleController,
                            prefixIcon: Remix.text,
                            hintText: AppHelper.translate('enter_article_title').toTitleCase(),
                          ),
                          const SizedBox(height: 24),

                          // === TAGS EDITOR ===
                          Text(
                            'Tags & Categories',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CustomTagEditor(
                              initialTags: formController.tags,
                              maxTags: 5,
                              showSuggestions: true,
                              suggestions: const ['tutorial', 'news', 'update', 'guide', 'announcement'],
                              onChanged: (tags) {
                                formController.tags.assignAll(tags);
                              },
                            ),
                          ),
                          const SizedBox(height: 24),

                          // === TEXT AREA (RICH TEXT EDITOR) ===
                          Text(
                            'Body & Content',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CustomTextArea(
                                contents: formController.contents,
                                isEditing: RxBool(false),
                                onSaveContent: formController.onContentSaved,
                                submit: formController.saveData,
                                hintText: AppHelper.translate('write_your_article_here'),
                              ),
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
}
