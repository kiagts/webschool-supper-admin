import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/setting/feature_page_setting_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/sheet/image_picker_sheet.dart';
import 'package:teraschool/utility/color_scheme.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/app_modal.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/image_field_widget.dart';

import '../../../utility/text_style.dart';

class FeatureSettingScreen extends StatefulWidget {
  const FeatureSettingScreen({super.key});

  @override
  State<FeatureSettingScreen> createState() => _FeatureSettingScreenState();
}

class _FeatureSettingScreenState extends State<FeatureSettingScreen> {
  late FeaturePageSettingController controller;

  // === TEMA FUTURISTIC & SMOOTH (SOFT PASTEL) ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFFE56A63); // Soft pastel coral
  final Color _surfaceColor = Colors.white;
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void initState() {
    super.initState();
    controller = Get.put(FeaturePageSettingController(context: context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.delete<FeaturePageSettingController>();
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
      fillColor: fillColor ?? _surfaceColor, // Seamless background color matching its container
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
    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),

          // Breadcrumb
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => context.go(Url.admin),
                  child: Text(
                    AppHelper.translate('dashboard').toTitleCase(),
                    style: bodyMedium(color: primary),
                  ),
                ),
                const Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  AppHelper.translate('feature_setting').toTitleCase(),
                  style: body(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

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
                    child: form(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget form() => Obx(
    () => FormBuilder(
      key: controller.formKey,
      child: StaggeredGrid.count(
        crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        children: [
          // ────────────────────────────────────── BANNER / HEADER ──────────────────────────────────────
          StaggeredGridTile.fit(
            crossAxisCellCount: 2,
            child: _buildImageField(
              'header_image',
              controller.headerImageController,
              controller.headerImage,
              AppHelper.translate('header_image').toTitleCase(),
            ),
          ),

          // ────────────────────────────────────── SECTIONS ──────────────────────────────────────
          ...controller.sections.asMap().entries.map((entry) {
            final sectionIndex = entry.key;
            final section = entry.value;

            return StaggeredGridTile.fit(
              crossAxisCellCount: 2,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _inputBg, // Soft gray background for sections
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SECTION HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppHelper.translate('section_${sectionIndex + 1}').toTitleCase(),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87),
                        ),
                        if (controller.sections.length > 1)
                          DynamicButton(
                            onTap: () => controller.removeSection(sectionIndex),
                            builder: (isHovered) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Remix.delete_bin_line, color: Colors.redAccent, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  AppHelper.translate('delete_section').toTitleCase(),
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

                    // SECTION TYPE
                    FormBuilderDropdown<String>(
                      name: 'section_type_$sectionIndex',
                      initialValue: controller.sectionTypeControllers[sectionIndex].text,
                      decoration: _futuristicInputDecoration('${AppHelper.translate('section_type').toTitleCase()}*'),
                      items: ['flyer', 'carousel_card']
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(AppHelper.translate(type).toTitleCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => controller.sectionTypeControllers[sectionIndex].text = value ?? 'flyer',
                      style: const TextStyle(fontSize: 14),
                      validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                    ),
                    const SizedBox(height: 16),

                    // SECTION TITLE
                    FormBuilderTextField(
                      name: 'section_title_$sectionIndex',
                      controller: controller.sectionTitleControllers[sectionIndex],
                      decoration: _futuristicInputDecoration('${AppHelper.translate('section_title').toTitleCase()}*'),
                      style: const TextStyle(fontSize: 14),
                      validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                    ),
                    const SizedBox(height: 16),

                    // SECTION SUBTITLE
                    FormBuilderTextField(
                      name: 'section_subtitle_$sectionIndex',
                      controller: controller.sectionSubtitleControllers[sectionIndex],
                      decoration: _futuristicInputDecoration('${AppHelper.translate('section_subtitle').toTitleCase()}*'),
                      style: const TextStyle(fontSize: 14),
                      validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                    ),
                    const SizedBox(height: 16),

                    // SECTION DESCRIPTION
                    FormBuilderTextField(
                      name: 'section_description_$sectionIndex',
                      controller: controller.sectionDescriptionControllers[sectionIndex],
                      decoration: _futuristicInputDecoration(AppHelper.translate('section_description').toTitleCase()),
                      style: const TextStyle(fontSize: 14),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),

                    // SECTION STYLING (Background & Stroke)
                    Row(
                      children: [
                        Expanded(
                          child: FormBuilderTextField(
                            name: 'section_background_color_$sectionIndex',
                            controller: controller.sectionBackgroundColorControllers[sectionIndex],
                            decoration: _futuristicInputDecoration(AppHelper.translate('section_background_color').toTitleCase(), hint: '#FFFFFF'),
                            style: const TextStyle(fontSize: 14),
                            validator: FormBuilderValidators.match(
                              RegExp(r'^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{8})$'),
                              errorText: AppHelper.translate('invalid_color_format'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FormBuilderTextField(
                            name: 'section_stroke_color_$sectionIndex',
                            controller: controller.sectionStrokeColorControllers[sectionIndex],
                            decoration: _futuristicInputDecoration(AppHelper.translate('section_stroke_color').toTitleCase(), hint: '#000000'),
                            style: const TextStyle(fontSize: 14),
                            validator: FormBuilderValidators.match(
                              RegExp(r'^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{8})$'),
                              errorText: AppHelper.translate('invalid_color_format'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: FormBuilderTextField(
                            name: 'section_stroke_width_$sectionIndex',
                            controller: controller.sectionStrokeWidthControllers[sectionIndex],
                            decoration: _futuristicInputDecoration(AppHelper.translate('section_stroke_width').toTitleCase(), hint: '0'),
                            style: const TextStyle(fontSize: 14),
                            validator: FormBuilderValidators.compose([
                              FormBuilderValidators.numeric(),
                              FormBuilderValidators.min(0),
                            ]),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ─────────────────────── BLOCKS ───────────────────────
                    ...section.blocks?.asMap().entries.map((blockEntry) {
                          final blockIndex = blockEntry.key;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: _surfaceColor, // Crisp white layer inside the gray section
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 2))],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // BLOCK HEADER
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      AppHelper.translate('block_${blockIndex + 1}').toTitleCase(),
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                    if (section.blocks!.isNotEmpty)
                                      DynamicButton(
                                        onTap: () => controller.removeBlock(sectionIndex, blockIndex),
                                        builder: (isHovered) => const Icon(Remix.delete_bin_line, color: Colors.redAccent, size: 16),
                                        backgroundColor: Colors.redAccent.withOpacity(0.1),
                                        hoverColor: Colors.redAccent.withOpacity(0.2),
                                        padding: const EdgeInsets.all(10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // BLOCK TITLE
                                FormBuilderTextField(
                                  name: 'block_title_${sectionIndex}_$blockIndex',
                                  controller: controller.blockTitleControllers[sectionIndex][blockIndex],
                                  decoration: _futuristicInputDecoration('${AppHelper.translate('block_title').toTitleCase()}*', fillColor: _inputBg),
                                  style: const TextStyle(fontSize: 14),
                                  validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                ),
                                const SizedBox(height: 16),

                                // BLOCK DESCRIPTION
                                FormBuilderTextField(
                                  name: 'block_description_${sectionIndex}_$blockIndex',
                                  controller: controller.blockDescriptionControllers[sectionIndex][blockIndex],
                                  decoration: _futuristicInputDecoration('${AppHelper.translate('block_description').toTitleCase()}*', fillColor: _inputBg),
                                  style: const TextStyle(fontSize: 14),
                                  maxLines: section.sectionType == 'flyer' ? 3 : 2,
                                  validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                ),
                                const SizedBox(height: 20),

                                // BLOCK IMAGE
                                _buildImageField(
                                  'block_image_${sectionIndex}_$blockIndex',
                                  controller.blockImageControllers[sectionIndex][blockIndex],
                                  controller.blockImages[sectionIndex][blockIndex],
                                  AppHelper.translate('block_image').toTitleCase(),
                                ),
                                const SizedBox(height: 20),

                                // BLOCK IMAGE SHAPE
                                FormBuilderDropdown<String>(
                                  name: 'block_image_shape_${sectionIndex}_$blockIndex',
                                  initialValue: controller.blockImageShapeControllers[sectionIndex][blockIndex].text,
                                  decoration: _futuristicInputDecoration(AppHelper.translate('block_image_shape').toTitleCase(), fillColor: _inputBg),
                                  items: ImageShape.values
                                      .map(
                                        (shape) => DropdownMenuItem(
                                          value: BlockItem.imageShapeString(shape),
                                          child: Text(shape.toString().split('.').last.toTitleCase()),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) => controller.blockImageShapeControllers[sectionIndex][blockIndex].text = value ?? BlockItem.imageShapeString(ImageShape.none)!,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        }).toList() ??
                        [],

                    // ADD BLOCK
                    const SizedBox(height: 8),
                    Center(
                      child: DynamicButton(
                        onTap: () => controller.addBlock(sectionIndex),
                        builder: (isHovered) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Remix.add_line, color: _primarySoft, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              AppHelper.translate('add_block').toTitleCase(),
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
                  ],
                ),
              ),
            );
          }),

          // FOOTER
          StaggeredGridTile.fit(
            crossAxisCellCount: 2,
            child: DynamicButton(
              onTap: controller.addSection,
              builder: (isHovered) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Remix.add_circle_line, color: Colors.teal, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    AppHelper.translate('add_section').toTitleCase(),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.teal),
                  ),
                ],
              ),
              backgroundColor: Colors.teal.withOpacity(0.1),
              hoverColor: Colors.teal.withOpacity(0.2),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          StaggeredGridTile.fit(
            crossAxisCellCount: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                '* ${AppHelper.translate('is_required')}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic, color: Colors.grey.shade500),
              ),
            ),
          ),

          StaggeredGridTile.fit(
            crossAxisCellCount: 2,
            child: Align(
              alignment: Alignment.bottomRight,
              child: DynamicButton(
                isLoading: controller.isSaving.value,
                onTap: () => controller.save(context: context),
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
          ),
        ],
      ),
    ),
  );

  // ────────────────────────────────────── BANNER & BLOCK IMAGE FIELD (Tanpa Border, Align Kiri) ──────────────────────────────────────
  Widget _buildImageField(String name, TextEditingController urlController, Rx<XFile?> fileImage, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.3),
      ),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft,
        child: ImageFieldWidget(
          imageUrl: urlController.text,
          fileImage: fileImage.value,
          width: 120,
          height: 120,
          borderRadius: 16, // Smoothed radius
          onTap: () => AppModal.show(
            context: context,
            builder: (ctx) => ImagePickerSheet(
              cameraTap: () async {
                var getImage = await StorageService.getImage(source: ImageSource.camera, context: context, disableCrop: true);
                if (getImage != null) fileImage.value = getImage;
                Navigator.pop(ctx);
              },
              galleryTap: () async {
                var getImage = await StorageService.getImage(source: ImageSource.gallery, context: context, disableCrop: true);
                if (getImage != null) fileImage.value = getImage;
                Navigator.pop(ctx);
              },
            ),
            alignment: Alignment.bottomCenter,
          ),
        ),
      ),
    ],
  );
}
