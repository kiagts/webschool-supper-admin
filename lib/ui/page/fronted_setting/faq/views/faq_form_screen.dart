// faq_form_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/faq_controller.dart';

class FAQFormScreen extends StatefulWidget {
  const FAQFormScreen({super.key});

  @override
  State<FAQFormScreen> createState() => _FAQFormScreenState();
}

class _FAQFormScreenState extends State<FAQFormScreen> {
  late FAQController controller;

  // === TEMA FUTURISTIC & SMOOTH (SOFT PASTEL) ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFFE56A63); // Soft pastel coral
  final Color _surfaceColor = Colors.white;
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void initState() {
    super.initState();
    controller = Get.put(FAQController(context: context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.delete<FAQController>();
    });
    super.dispose();
  }

  // --- FUTURISTIC INPUT DECORATION ---
  InputDecoration _futuristicInputDecoration(String label, {String? hint, Color? fillColor}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: fillColor ?? _surfaceColor, // Seamless background
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // === HEADER (Desktop vs Mobile) ===
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: isMobile ? _buildMobileHeader(context) : _buildDesktopHeader(context),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 30 : 20),
                    decoration: BoxDecoration(
                      color: _surfaceColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                    ),
                    child: _buildForm(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER BUILDERS
  // ==========================================

  Widget _buildDesktopHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppHelper.translate('faq_setting').toTitleCase(), // Anda bisa sesuaikan key translatenya
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage frequently asked questions', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        _buildBackButton(iconOnly: false),
      ],
    );
  }

  Widget _buildMobileHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppHelper.translate('faq_setting').toTitleCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage FAQs', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        _buildBackButton(iconOnly: true),
      ],
    );
  }

  // Tombol kembali (Back) untuk menggantikan fungsi breadcrumb
  Widget _buildBackButton({required bool iconOnly}) {
    return SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () => context.go(Url.admin), // Mengarah kembali ke dashboard/admin
        backgroundColor: Colors.white,
        hoverColor: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        padding: EdgeInsets.symmetric(horizontal: iconOnly ? 14 : 16),
        builder: (isHovered) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Remix.arrow_left_line, size: 16, color: Colors.black87),
              if (!iconOnly) ...[
                const SizedBox(width: 6),
                Text(
                  AppHelper.translate('back').toTitleCase(),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------------
  // Form Body
  // -----------------------------------------------------------------
  Widget _buildForm() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: LoadingAnimationWidget());
      }

      return FormBuilder(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title ──
            FormBuilderTextField(
              name: 'title',
              controller: controller.titleController,
              style: const TextStyle(fontSize: 14),
              decoration: _futuristicInputDecoration('${AppHelper.translate('title').toTitleCase()}*', fillColor: _inputBg),
              validator: FormBuilderValidators.required(),
            ),
            const SizedBox(height: 24),

            // ── Description ──
            FormBuilderTextField(
              name: 'description',
              controller: controller.descriptionController,
              style: const TextStyle(fontSize: 14),
              decoration: _futuristicInputDecoration(AppHelper.translate('description').toTitleCase(), fillColor: _inputBg),
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // ── QA Section Header ──
            Row(
              children: [
                Text(
                  AppHelper.translate('questions_and_answers').toTitleCase(),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _primarySoft.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${controller.qaList.length} ${AppHelper.translate('items').toLowerCase()}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primarySoft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Dynamic QA Cards ──
            ...controller.qaList.asMap().entries.map((entry) {
              final index = entry.key;
              return _buildQACard(index);
            }),

            const SizedBox(height: 8),

            // ── Add QA Button ──
            Center(
              child: DynamicButton(
                onTap: controller.addQA,
                builder: (isHovered) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.add_line, color: _primarySoft, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      AppHelper.translate('add_question').toTitleCase(),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _primarySoft),
                    ),
                  ],
                ),
                backgroundColor: _primarySoft.withOpacity(0.1),
                hoverColor: _primarySoft.withOpacity(0.2),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            const SizedBox(height: 40),

            // ── Save Button ──
            Align(
              alignment: Alignment.bottomRight,
              child: DynamicButton(
                isLoading: controller.isSaving.value,
                onTap: controller.save,
                builder: (isHovered) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Remix.save_line, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      AppHelper.translate('save').toUpperCase(),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1.0),
                    ),
                  ],
                ),
                backgroundColor: _primarySoft,
                hoverColor: _primarySoft.withOpacity(0.8),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ],
        ),
      );
    });
  }

  // -----------------------------------------------------------------
  // QA Card – Dynamic Add / Delete (Smooth Container)
  // -----------------------------------------------------------------
  Widget _buildQACard(int index) {
    final canDelete = controller.qaList.length > 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _inputBg, // Soft nested background setting apart the QA blocks
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Question # + Delete
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppHelper.translate('question')} ${index + 1}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
              if (canDelete)
                DynamicButton(
                  onTap: () => controller.removeQA(index),
                  builder: (isHovered) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Remix.delete_bin_line, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        AppHelper.translate('delete').toTitleCase(),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.redAccent),
                      ),
                    ],
                  ),
                  backgroundColor: Colors.redAccent.withOpacity(0.1),
                  hoverColor: Colors.redAccent.withOpacity(0.2),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  borderRadius: BorderRadius.circular(10),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // Question Field
          FormBuilderTextField(
            name: 'question_$index',
            controller: controller.questionControllers[index],
            style: const TextStyle(fontSize: 14),
            decoration: _futuristicInputDecoration(
              '${AppHelper.translate('question')}*',
              fillColor: _surfaceColor, // Crisp white inside gray container
            ),
            validator: FormBuilderValidators.required(),
          ),
          const SizedBox(height: 16),

          // Answer Field
          FormBuilderTextField(
            name: 'answer_$index',
            controller: controller.answerControllers[index],
            style: const TextStyle(fontSize: 14),
            decoration: _futuristicInputDecoration('${AppHelper.translate('answer')}*', fillColor: _surfaceColor),
            maxLines: 6,
            validator: FormBuilderValidators.required(),
          ),
        ],
      ),
    );
  }
}
