import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/question/question_group_model.dart';
import 'package:teraschool/model/question/question_model.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/view_question_content.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_markdown_plus_latex/flutter_markdown_plus_latex.dart';
import 'package:markdown/markdown.dart' as md;

import '../controllers/public_course_lesson_question_controller.dart';

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;
  final Color backgroundColor;

  _StickyHeaderDelegate({required this.child, required this.height, required this.backgroundColor});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: backgroundColor, child: child);
  }

  @override
  double get maxExtent => height;
  @override
  double get minExtent => height;
  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate oldDelegate) {
    return oldDelegate.height != height || oldDelegate.child != child || oldDelegate.backgroundColor != backgroundColor;
  }
}

class PublicCourseLessonQuestionScreen extends StatefulWidget {
  final List<dynamic> questions;
  final void Function(List<dynamic> updatedQuestionIds) onSave;

  const PublicCourseLessonQuestionScreen({
    super.key,
    required this.questions,
    required this.onSave,
  });

  @override
  State<PublicCourseLessonQuestionScreen> createState() => _PublicCourseLessonQuestionScreenState();
}

class _PublicCourseLessonQuestionScreenState extends State<PublicCourseLessonQuestionScreen> {
  late PublicCourseLessonQuestionController _controller;
  late TextEditingController _searchCtrl;
  Timer? _debounceTimer;

  final RxInt _activeTabIndex = 0.obs;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _warningSoft = const Color(0xFFF6C23E);
  final Color _dangerSoft = const Color(0xFFE56A63);

  @override
  void initState() {
    super.initState();
    _controller = Get.put(
      PublicCourseLessonQuestionController(context: context),
      tag: 'lesson_question_${widget.questions.hashCode}',
    );
    _controller.initializeQuestions(widget.questions);
    _searchCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<PublicCourseLessonQuestionController>(tag: 'lesson_question_${widget.questions.hashCode}')) {
        Get.delete<PublicCourseLessonQuestionController>(tag: 'lesson_question_${widget.questions.hashCode}', force: true);
      }
    });
    super.dispose();
  }

  void _onSearchTextChanged(String text) {
    _debounceTimer?.cancel();
    _controller.searchQuery.value = text;
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _controller.updateDisplayQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = ResponsiveBuilder.isDesktop(context);

    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        title: const Text(
          "Select Exam Questions",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DynamicButton(
              onTap: () {
                widget.onSave(_controller.addedQuestionIds.toList());
                Navigator.pop(context);
              },
              builder: (isHovered) => const Row(
                children: [
                  Icon(Remix.save_3_line, color: Colors.white, size: 14),
                  SizedBox(width: 6),
                  Text(
                    'Save Selection',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ],
              ),
              backgroundColor: _primarySoft,
              hoverColor: _primarySoft.withOpacity(0.85),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: isDesktop ? Border.all(color: Colors.grey.shade200) : null,
              boxShadow: isDesktop ? [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, -2))] : [],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _StickyHeaderDelegate(
                      height: 60,
                      backgroundColor: Colors.white,
                      child: Container(
                        padding: EdgeInsets.only(left: isDesktop ? 24 : 16, right: isDesktop ? 24 : 16, top: 16, bottom: 4),
                        alignment: Alignment.center,
                        child: _buildCompactTabs(),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16, vertical: 12),
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCompactSearchBar(),
                            if (_activeTabIndex.value == 1) ...[
                              const SizedBox(height: 12),
                              _buildBreadcrumbs(),
                            ],
                            const SizedBox(height: 10),
                            _buildBatchActionsRow(),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16),
                      child: Obx(() {
                        if (_activeTabIndex.value == 0) return _buildAddedQuestionsContent();
                        return _buildBrowseContent();
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildCompactTabs() {
    return Obx(
      () => Container(
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Expanded(
              child: _buildTabItem(index: 0, title: 'Selected (${_controller.totalAddedItems.value})', icon: Remix.checkbox_circle_line, isActive: _activeTabIndex.value == 0),
            ),
            Expanded(
              child: _buildTabItem(index: 1, title: 'Browse Bank', icon: Remix.folder_open_line, isActive: _activeTabIndex.value == 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem({required int index, required String title, required IconData icon, required bool isActive}) {
    return InkWell(
      onTap: () {
        _activeTabIndex.value = index;
        _searchCtrl.clear();
        _controller.searchQuery.value = '';
      },
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 1))] : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? _primarySoft : Colors.grey.shade500),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: isActive ? FontWeight.w600 : FontWeight.w500, color: isActive ? _primarySoft : Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSearchBar() {
    return SizedBox(
      height: 38,
      child: TextField(
        controller: _searchCtrl,
        onChanged: _onSearchTextChanged,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
        decoration: InputDecoration(
          hintText: _activeTabIndex.value == 0 ? "Search selected questions..." : "Search folders or questions...",
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          prefixIcon: Icon(Remix.search_line, size: 16, color: Colors.grey.shade400),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  iconSize: 14,
                  splashRadius: 20,
                  onPressed: () {
                    _searchCtrl.clear();
                    _controller.searchQuery.value = '';
                    _debounceTimer?.cancel();
                    _activeTabIndex.value == 1 ? _controller.refreshDirectory() : _controller.updateDisplayQuestions();
                  },
                  icon: Icon(Remix.close_circle_fill, color: Colors.grey.shade400),
                )
              : null,
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildBreadcrumbs() {
    return Obx(() {
      List<Widget> trails = [
        InkWell(
          onTap: () => _controller.goToBreadcrumb(-1),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: _controller.breadcrumbs.isEmpty ? _primarySoft.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Remix.folder_2_fill, size: 12, color: _primarySoft),
                const SizedBox(width: 4),
                Text(
                  'Root',
                  style: TextStyle(fontWeight: FontWeight.w600, color: _primarySoft, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ];

      for (int i = 0; i < _controller.breadcrumbs.length; i++) {
        bool isLast = i == _controller.breadcrumbs.length - 1;
        trails.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(Remix.arrow_right_s_line, size: 12, color: Colors.grey.shade400),
          ),
        );
        trails.add(
          InkWell(
            onTap: isLast ? null : () => _controller.goToBreadcrumb(i),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: isLast ? _primarySoft.withOpacity(0.1) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
              child: Text(
                _controller.breadcrumbs[i].title ?? 'Unknown',
                style: TextStyle(fontWeight: isLast ? FontWeight.w700 : FontWeight.w500, color: isLast ? _primarySoft : Colors.grey.shade500, fontSize: 11),
              ),
            ),
          ),
        );
      }
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: trails),
      );
    });
  }

  Widget _buildBatchActionsRow() {
    return Obx(() {
      if (_activeTabIndex.value == 0 && _controller.displayAddedQuestions.isNotEmpty) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              onTap: () => _controller.removeAllAddedQuestions(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: _dangerSoft.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.delete_bin_line, size: 14, color: _dangerSoft),
                    const SizedBox(width: 6),
                    Text(
                      "Clear Selection",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _dangerSoft),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      } else if (_activeTabIndex.value == 1 && _controller.displayQuestions.isNotEmpty) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              onTap: () => _controller.addAllDisplayedQuestions(),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: _primarySoft.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.check_double_line, size: 14, color: _primarySoft),
                    const SizedBox(width: 6),
                    Text(
                      "Select All Displayed",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _primarySoft),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    });
  }

  Widget _buildAddedQuestionsContent() {
    if (_controller.isLoading.value && _controller.displayAddedQuestions.isEmpty) return const SizedBox(height: 150, child: LoadingAnimationWidget());
    if (_controller.displayAddedQuestions.isEmpty) return _buildEmptyState(icon: Remix.inbox_line, title: "No Questions Selected", subtitle: "Switch to 'Browse Bank' to add some.");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MasonryGridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 80),
          crossAxisCount: ResponsiveBuilder.isMobile(context) ? 1 : 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          itemCount: _controller.displayAddedQuestions.length,
          itemBuilder: (context, index) {
            final question = _controller.displayAddedQuestions[index];
            return _SelectableQuestionCardWidget(
              question: question,
              index: index,
              isAdded: true,
              primaryColor: _primarySoft,
              groupName: _controller.getGroupName(question.groupId),
              onToggleAdd: () => _controller.toggleQuestionSelection(question),
              onTap: () => _showQuestionDetailsBottomSheet(context, question),
            );
          },
        ),
        if (_controller.hasMoreAddedPages.value)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: DynamicButton(
                onTap: () => _controller.loadMoreAddedQuestions(),
                builder: (_) => const Text(
                  "Load More",
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                ),
                backgroundColor: _primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBrowseContent() {
    if (_controller.isLoading.value && _controller.currentGroups.isEmpty && _controller.displayQuestions.isEmpty) return const SizedBox(height: 150, child: Center(child: LoadingAnimationWidget()));
    if (_controller.currentGroups.isEmpty && _controller.displayQuestions.isEmpty && _controller.searchQuery.value.isEmpty) return _buildEmptyState(icon: Remix.folder_open_line, title: "Empty Folder", subtitle: "There are no questions here.");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_controller.currentGroups.isNotEmpty) ...[
          const Text(
            "Folders",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          MasonryGridView.count(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: ResponsiveBuilder.isMobile(context) ? 2 : 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            itemCount: _controller.currentGroups.length,
            itemBuilder: (context, index) => _SelectableFolderCardWidget(group: _controller.currentGroups[index], primaryColor: _primarySoft, onTap: () => _controller.enterGroup(_controller.currentGroups[index])),
          ),
          const SizedBox(height: 24),
        ],
        if (_controller.displayQuestions.isNotEmpty) ...[
          const Text(
            "Questions",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          MasonryGridView.count(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 80),
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: ResponsiveBuilder.isMobile(context) ? 1 : 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            itemCount: _controller.displayQuestions.length,
            itemBuilder: (context, index) {
              final question = _controller.displayQuestions[index];
              return _SelectableQuestionCardWidget(
                question: question,
                index: index,
                isAdded: _controller.addedQuestionIds.contains(question.id),
                primaryColor: _primarySoft,
                onToggleAdd: () => _controller.toggleQuestionSelection(question),
                onTap: () => _showQuestionDetailsBottomSheet(context, question),
              );
            },
          ),
        ],
        if (_controller.searchQuery.value.isNotEmpty && _controller.displayQuestions.isEmpty && _controller.currentGroups.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Text("No matches found for your search.", style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            ),
          ),
        if (_controller.hasMorePages.value)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: DynamicButton(
                onTap: () => _controller.loadMore(),
                builder: (_) => const Text(
                  "Load More",
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
                ),
                backgroundColor: _primarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState({required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: _primarySoft.withOpacity(0.05), shape: BoxShape.circle),
            child: Icon(icon, size: 48, color: _primarySoft.withOpacity(0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
        ],
      ),
    );
  }

  void _showQuestionDetailsBottomSheet(BuildContext context, QuestionModel item) {
    // Implementasi Modal Bottom Sheet Sama dengan Referensi
    // (Anda dapat mem-paste _showQuestionDetailsBottomSheet yang ada di[cite: 19] dengan aman)
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        padding: const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Question Detail',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: _warningSoft.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Remix.medal_line, size: 14, color: _warningSoft),
                      const SizedBox(width: 6),
                      Text(
                        '${item.mark} Marks',
                        style: TextStyle(fontSize: 12, color: _warningSoft.withOpacity(0.9), fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ViewQuestionContent(question: item),
                    const SizedBox(height: 24),
                    if (item.questionType == QuestionType.mcqSingleAnswer || item.questionType == QuestionType.mcqMultipleAnswer) ...[
                      Text(
                        "Options:",
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: (item.mcqOptions ?? []).map((opt) {
                            final isCorrect = item.mcqAnswers?.contains(opt.id) ?? false;
                            final String letter = String.fromCharCode(65 + (item.mcqOptions?.indexOf(opt) ?? 0));
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              decoration: BoxDecoration(
                                color: isCorrect ? _successSoft.withOpacity(0.05) : Colors.white,
                                border: Border.all(color: isCorrect ? _successSoft.withOpacity(0.4) : Colors.transparent),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$letter.',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? _successSoft : Colors.grey.shade400, fontSize: 13),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: MarkdownBody(
                                      data: opt.text ?? '',
                                      styleSheet: MarkdownStyleSheet(p: TextStyle(fontSize: 13, height: 1.5, color: isCorrect ? Colors.green.shade800 : Colors.black87)),
                                      builders: {'latex': LatexElementBuilder()},
                                      extensionSet: md.ExtensionSet([LatexBlockSyntax()], [LatexInlineSyntax()]),
                                    ),
                                  ),
                                  if (isCorrect) ...[const SizedBox(width: 10), Icon(Remix.checkbox_circle_fill, color: _successSoft, size: 18)],
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                    if (item.explanation != null && item.explanation!.trim().isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Text(
                        "Explanation:",
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 8),
                      Text(item.explanation!, style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.5)),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// CUSTOM WIDGETS
// =========================================================================

class _SelectableFolderCardWidget extends StatelessWidget {
  final QuestionGroupModel group;
  final Color primaryColor;
  final VoidCallback onTap;

  const _SelectableFolderCardWidget({required this.group, required this.primaryColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Remix.folder_2_fill, color: primaryColor.withOpacity(0.8), size: 24),
            const SizedBox(height: 12),
            Text(
              group.title ?? 'Untitled',
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableQuestionCardWidget extends StatelessWidget {
  final QuestionModel question;
  final int index;
  final bool isAdded;
  final Color primaryColor;
  final String? groupName;
  final VoidCallback onToggleAdd;
  final VoidCallback onTap;

  const _SelectableQuestionCardWidget({required this.question, required this.index, required this.isAdded, required this.primaryColor, this.groupName, required this.onToggleAdd, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isAdded ? primaryColor.withOpacity(0.02) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isAdded ? primaryColor.withOpacity(0.5) : Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          '#${index + 1}',
                          style: TextStyle(fontSize: 11, color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (groupName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            groupName!,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.black87.withOpacity(0.7)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: onToggleAdd,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: isAdded ? Colors.red.withOpacity(0.08) : primaryColor.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(isAdded ? Remix.close_line : Remix.add_line, size: 14, color: isAdded ? Colors.red : primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          isAdded ? "Remove" : "Select",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isAdded ? Colors.red : primaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ViewQuestionContent(question: question),
          ],
        ),
      ),
    );
  }
}
