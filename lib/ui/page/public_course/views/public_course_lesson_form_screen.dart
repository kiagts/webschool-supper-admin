import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:form_field_validator/form_field_validator.dart';
// Asumsi widget player Youtube Teraschool tersedia:
import 'package:teraschool/widget/youtube_video_player.dart';

import '../../../../model/marketplace/course/public_course_lesson_model.dart';
import '../../../../routes/go_routes_config.dart';
import '../../../../utility/app_decoration.dart';
import '../../../../utility/responsive_builder.dart';
import '../../../../widget/dynamic_button.dart';
import '../controllers/public_course_lesson_form_controller.dart';
import 'public_course_lesson_question_screen.dart';

class PublicCourseLessonFormScreen extends StatefulWidget {
  final PublicCourseLessonModel? lesson;
  final String sectionId;
  final int newLessonNumber;

  const PublicCourseLessonFormScreen({
    super.key,
    this.lesson,
    required this.sectionId,
    required this.newLessonNumber,
  });

  @override
  State<PublicCourseLessonFormScreen> createState() => _PublicCourseLessonFormScreenState();
}

class _PublicCourseLessonFormScreenState extends State<PublicCourseLessonFormScreen> {
  late final PublicCourseLessonFormController formCtrl;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _accentGlow = const Color(0xFFE56A63).withValues(alpha: 0.15);

  @override
  void initState() {
    super.initState();
    formCtrl = Get.put(
      PublicCourseLessonFormController(
        editingLesson: widget.lesson,
        sectionId: widget.sectionId,
        newLessonNumber: widget.newLessonNumber,
      ),
    );
  }

  @override
  void dispose() {
    Get.delete<PublicCourseLessonFormController>();
    super.dispose();
  }

  void _onSave() {
    final model = formCtrl.buildLessonModel(context);
    if (model != null) {
      Navigator.pop(context, model);
    }
  }

  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, int maxLines = 1, bool isRequired = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: maxLines == 1 ? 45 : null,
          child: TextFormField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: AppDecoration.inputTextStyle(context),
            validator: isRequired ? MultiValidator([RequiredValidator(errorText: 'Required')]).call : null,
            decoration: AppDecoration.customInputDecoration(
              context,
              hintText: 'Enter $title...',
              borderRadius: 8,
              bgColor: const Color(0xFFF9FAFB),
            ).copyWith(isDense: true),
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
          widget.lesson == null ? 'CREATE LESSON' : 'EDIT LESSON',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Form(
        key: formCtrl.formKey,
        child: Align(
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
                  boxShadow: [BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10))],
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === HEADER ===
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Remix.book_open_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lesson Properties',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text('Configure lesson content and configuration.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // === GENERAL INFO ===
                    _futuristicInputField('Lesson Title', formCtrl.titleCtrl, isRequired: true),
                    const SizedBox(height: 16),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lesson Type',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
                              ),
                              const SizedBox(height: 6),
                              Obx(
                                () => Container(
                                  height: 45,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<PublicLessonType>(
                                      value: formCtrl.selectedType.value,
                                      isExpanded: true,
                                      icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500, size: 16),
                                      style: AppDecoration.inputTextStyle(context),
                                      items: PublicLessonType.values
                                          .map(
                                            (t) => DropdownMenuItem(
                                              value: t,
                                              child: Text(t.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (v) => formCtrl.selectedType.value = v!,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _futuristicInputField('Estimated Duration (Seconds)', formCtrl.durationCtrl, type: TextInputType.number),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 24),

                    // === DYNAMIC CONTENT FIELDS ===
                    Obx(() {
                      if (formCtrl.selectedType.value == PublicLessonType.video) {
                        return _buildVideoSection();
                      } else if (formCtrl.selectedType.value == PublicLessonType.reading) {
                        return _buildReadingSection();
                      } else {
                        return _buildQuizSection();
                      }
                    }),

                    const SizedBox(height: 24),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 24),

                    // === ACCESS CONFIGURATION ===
                    const Text(
                      'ACCESS CONFIGURATION',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Remix.lock_unlock_line, color: Color(0xFF23C16B), size: 18),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Free Preview',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                  ),
                                  Text('Allow access without purchasing', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                ],
                              ),
                            ],
                          ),
                          Obx(
                            () => CupertinoSwitch(
                              activeTrackColor: const Color(0xFF23C16B),
                              value: formCtrl.isFreePreview.value,
                              onChanged: (v) => formCtrl.isFreePreview.value = v,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // === ACTION BUTTON ===
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: DynamicButton(
                        onTap: _onSave,
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        builder: (isHovered) {
                          return const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SAVE LESSON',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                              ),
                              SizedBox(width: 8),
                              Icon(Remix.check_line, color: Colors.white, size: 16),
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

  // --- Video Section with Validation[cite: 25] ---
  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VIDEO CONTENT',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),

        Text(
          'YouTube URL*',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 45,
                child: TextFormField(
                  controller: formCtrl.videoUrlCtrl,
                  style: AppDecoration.inputTextStyle(context),
                  validator: MultiValidator([RequiredValidator(errorText: 'Required'), PatternValidator(r'^(https?\:\/\/)?(www\.youtube\.com|youtu\.?be)\/.+$', errorText: 'Invalid YouTube URL')]).call,
                  decoration: AppDecoration.customInputDecoration(context, hintText: 'Enter YouTube URL...', borderRadius: 8, bgColor: const Color(0xFFF9FAFB)).copyWith(isDense: true),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Obx(
              () => DynamicButton(
                isLoading: formCtrl.validatingVideo.value,
                onTap: () => formCtrl.validateVideoUrl(context),
                backgroundColor: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                builder: (_) => Icon(Remix.check_line, color: Colors.grey.shade600, size: 20),
              ),
            ),
          ],
        ),
        Obx(() {
          if (formCtrl.isVideoValid.value != null) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                formCtrl.isVideoValid.value == true ? 'Video URL is valid and connected.' : 'Invalid YouTube URL or unreachable.',
                style: TextStyle(fontSize: 11, color: formCtrl.isVideoValid.value == true ? Colors.green : Colors.redAccent),
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        const SizedBox(height: 16),
        // Video Preview Widget[cite: 25]
        Obx(() {
          if (formCtrl.validVideoUrl.value != null && formCtrl.isVideoValid.value == true) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Video Preview',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: ResponsiveBuilder.isMobile(context) ? double.infinity : 500),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: YoutubeVideoPlayerWidget(youtubeUrl: formCtrl.validVideoUrl.value!),
                    ),
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  // --- Reading Section with Upload PDF ---
  Widget _buildReadingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DOCUMENT ASSET',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),

        Text(
          'PDF Document File*',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: formCtrl.upLoading.value ? null : () => formCtrl.pickAndUploadFile(context),
                child: Container(
                  height: 45,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          formCtrl.lessonDocumentName.value ?? 'Tap to Upload PDF Document',
                          style: TextStyle(fontSize: 13, color: formCtrl.lessonDocumentName.value != null ? Colors.black87 : Colors.grey.shade500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      formCtrl.upLoading.value ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Remix.upload_cloud_2_line, color: Colors.grey.shade500, size: 18),
                    ],
                  ),
                ),
              ),
              if (formCtrl.uploadProgress.value > 0 && formCtrl.uploadProgress.value < 100)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: formCtrl.uploadProgress.value / 100, backgroundColor: _primarySoft.withValues(alpha: 0.2), valueColor: AlwaysStoppedAnimation<Color>(_primarySoft)),
                      const SizedBox(height: 4),
                      Text('${formCtrl.uploadProgress.value.toStringAsFixed(1)}% Uploading...', style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // --- Quiz Section with Manage Question ---
  Widget _buildQuizSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUIZ PROPERTIES',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _futuristicInputField('Passing Grade (%)', formCtrl.quizPassingGradeCtrl, type: TextInputType.number)),
            const SizedBox(width: 16),
            Expanded(child: _futuristicInputField('Max Attempts', formCtrl.quizAttemptsCtrl, type: TextInputType.number)),
          ],
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(Remix.question_answer_line, color: _primarySoft, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Question Mapping',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    Obx(
                      () => Text(
                        '${formCtrl.quizQuestionIds.length} Questions Selected',
                        style: TextStyle(fontSize: 11, color: formCtrl.quizQuestionIds.isEmpty ? Colors.grey.shade500 : _primarySoft, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  pushScreen(
                    context: context,
                    widget: PublicCourseLessonQuestionScreen(
                      questions: formCtrl.quizQuestionIds.toList(),
                      onSave: (updatedQuestionIds) {
                        formCtrl.quizQuestionIds.assignAll(updatedQuestionIds.cast<String>());
                      },
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _primarySoft,
                  elevation: 0,
                  side: BorderSide(color: _primarySoft.withValues(alpha: 0.3)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Manage', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
