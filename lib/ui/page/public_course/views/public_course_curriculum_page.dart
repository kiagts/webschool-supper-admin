import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

import '../../../../model/marketplace/course/public_course_lesson_model.dart';
import '../../../../model/marketplace/course/public_course_section_model.dart';
import '../controllers/public_course_curriculum_controller.dart';

// 🔹 PENTING: Import utility pushScreen dan Screen Lesson
import 'package:teraschool/routes/go_routes_config.dart';
import 'public_course_lesson_form_screen.dart';

class PublicCourseCurriculumPage extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const PublicCourseCurriculumPage({super.key, required this.courseId, required this.courseTitle});

  @override
  State<PublicCourseCurriculumPage> createState() => _PublicCourseCurriculumPageState();
}

class _PublicCourseCurriculumPageState extends State<PublicCourseCurriculumPage> {
  late final PublicCourseCurriculumController builderCtrl;

  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _bgScaffold = const Color(0xFFFAFAFA);
  final Color _textMain = const Color(0xFF2D3748);
  final Color _textMuted = const Color(0xFF718096);

  @override
  void initState() {
    super.initState();
    builderCtrl = Get.put(PublicCourseCurriculumController(courseId: widget.courseId));

    ever(builderCtrl.successMessage, (String msg) {
      if (msg.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(fontSize: 13)),
            backgroundColor: _primarySoft,
            behavior: SnackBarBehavior.floating,
          ),
        );
        builderCtrl.successMessage.value = '';
      }
    });
  }

  @override
  void dispose() {
    Get.delete<PublicCourseCurriculumController>();
    super.dispose();
  }

  // ==========================================
  // NAVIGATION & DIALOGS
  // ==========================================

  void _showAddSectionDialog() {
    final titleCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          "New Section",
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15, color: _textMain),
        ),
        content: _CustomInput(controller: titleCtrl, hint: "Section Title (e.g., Introduction)"),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: _textMuted, fontSize: 13)),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty) {
                builderCtrl.addSection(titleCtrl.text.trim());
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primarySoft,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Add", style: TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  // 🔹 METODE BARU: Navigasi menggunakan pushScreen dan mengambil balikan
  Future<void> _navigateToAddOrEditLesson({
    required String sectionId,
    PublicCourseLessonModel? existingLesson,
    required int nextLessonNumber,
  }) async {
    final result = await pushScreen(
      context: context,
      widget: PublicCourseLessonFormScreen(
        sectionId: sectionId,
        newLessonNumber: nextLessonNumber,
        lesson: existingLesson,
      ),
    );

    // Jika form disave (tidak ditekan back), masukkan ke memori
    if (result != null && result is PublicCourseLessonModel) {
      builderCtrl.addOrUpdateLessonToMemory(result);
    }
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Remix.arrow_left_line, color: _textMain, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              "Curriculum Builder",
              style: TextStyle(color: _textMain, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              widget.courseTitle,
              style: TextStyle(color: _textMuted, fontSize: 11, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: Obx(
              () => ElevatedButton(
                onPressed: builderCtrl.isSaving.value ? null : () => builderCtrl.saveCurriculum(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primarySoft,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: builderCtrl.isSaving.value
                    ? const SizedBox(height: 14, width: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Remix.save_3_line, size: 14),
                          SizedBox(width: 6),
                          Text("Save", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Obx(() {
            if (builderCtrl.isLoading.value) return Center(child: CircularProgressIndicator(color: _primarySoft, strokeWidth: 2));

            return ListView(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 20, vertical: 24),
              physics: const BouncingScrollPhysics(),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Sections",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _textMain),
                    ),
                    InkWell(
                      onTap: _showAddSectionDialog,
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            Icon(Remix.add_line, color: _primarySoft, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              "New Section",
                              style: TextStyle(color: _primarySoft, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (builderCtrl.sections.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Text("Curriculum is empty. Start by adding a section.", style: TextStyle(color: _textMuted, fontSize: 13)),
                    ),
                  )
                else
                  ...builderCtrl.sections
                      .map(
                        (sec) => _SectionCard(
                          section: sec,
                          // 🔹 Panggil navigasi ke Form
                          onAddLesson: () => _navigateToAddOrEditLesson(sectionId: sec.id, nextLessonNumber: sec.lessons.length + 1),
                          onEditLesson: (lesson) => _navigateToAddOrEditLesson(sectionId: sec.id, existingLesson: lesson, nextLessonNumber: lesson.lessonNumber),
                          onDelete: () => builderCtrl.deleteSection(sec.id),
                          onDeleteLesson: (lessonId) => builderCtrl.deleteLesson(sec.id, lessonId),
                          primaryColor: _primarySoft,
                          textMain: _textMain,
                          textMuted: _textMuted,
                        ),
                      )
                      ,
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ==========================================
// COMPONENT: Section Card
// ==========================================
class _SectionCard extends StatelessWidget {
  final PublicCourseSectionModel section;
  final VoidCallback onAddLesson;
  final Function(PublicCourseLessonModel) onEditLesson; // 🔹 Added Edit Callback
  final VoidCallback onDelete;
  final Function(String) onDeleteLesson;
  final Color primaryColor;
  final Color textMain;
  final Color textMuted;

  const _SectionCard({
    required this.section,
    required this.onAddLesson,
    required this.onEditLesson,
    required this.onDelete,
    required this.onDeleteLesson,
    required this.primaryColor,
    required this.textMain,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    final isExpanded = ValueNotifier<bool>(true);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => isExpanded.value = !isExpanded.value,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      "S${section.sectionNumber}",
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: textMuted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      section.title,
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: textMain),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Remix.delete_bin_line, color: Colors.red.shade300, size: 16),
                    onPressed: onDelete,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    splashRadius: 20,
                  ),
                  const SizedBox(width: 12),
                  ValueListenableBuilder<bool>(
                    valueListenable: isExpanded,
                    builder: (ctx, expanded, _) => Icon(expanded ? Remix.arrow_up_s_line : Remix.arrow_down_s_line, color: textMuted, size: 18),
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: isExpanded,
            builder: (ctx, expanded, _) => expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        if (section.lessons.isNotEmpty) const SizedBox(height: 4),
                        ...section.lessons
                            .map(
                              (lesson) => _LessonItem(
                                lesson: lesson,
                                onEdit: () => onEditLesson(lesson), // 🔹 Trigger edit on tap
                                onDelete: () => onDeleteLesson(lesson.id),
                                textMain: textMain,
                                textMuted: textMuted,
                              ),
                            )
                            ,
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: onAddLesson,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Remix.add_line, color: primaryColor, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  "Add Lesson",
                                  style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// COMPONENT: Lesson Item
// ==========================================
class _LessonItem extends StatelessWidget {
  final PublicCourseLessonModel lesson;
  final VoidCallback onEdit; // 🔹 Ditambahkan
  final VoidCallback onDelete;
  final Color textMain;
  final Color textMuted;

  const _LessonItem({required this.lesson, required this.onEdit, required this.onDelete, required this.textMain, required this.textMuted});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit, // 🔹 Klik baris untuk mengedit
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(lesson.type == PublicLessonType.video ? Remix.play_circle_line : Remix.file_text_line, color: textMuted.withValues(alpha: 0.5), size: 16),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${lesson.lessonNumber}. ${lesson.title}",
                    style: TextStyle(fontSize: 13, color: textMain, fontWeight: FontWeight.w400),
                  ),
                ),
                if (lesson.isFreePreview)
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      "FREE",
                      style: TextStyle(color: Colors.green.shade600, fontSize: 10, fontWeight: FontWeight.w500),
                    ),
                  ),
                IconButton(
                  icon: Icon(Remix.close_line, color: textMuted.withValues(alpha: 0.6), size: 16),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 16,
                  onPressed: onDelete, // 🔹 Hapus
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// COMPONENT: Custom Input for Dialogs
// ==========================================
class _CustomInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _CustomInput({required this.controller, required this.hint}) : keyboardType = TextInputType.text;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }
}
