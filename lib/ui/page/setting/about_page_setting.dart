import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/setting/about_page_setting_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/sheet/image_picker_sheet.dart';
import 'package:teraschool/utility/color_scheme.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/app_modal.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/file_or_image_picker_sheet.dart';
import 'package:teraschool/widget/image_field_widget.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';

import '../../../utility/text_style.dart';

class AboutSettingScreen extends StatefulWidget {
  const AboutSettingScreen({super.key});

  @override
  State<AboutSettingScreen> createState() => _AboutSettingScreenState();
}

class _AboutSettingScreenState extends State<AboutSettingScreen> {
  late AboutPageSettingController controller;

  // === TEMA FUTURISTIC & SMOOTH (SOFT PASTEL) ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFFE56A63); // Soft pastel red/coral
  final Color _surfaceColor = Colors.white;
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void initState() {
    super.initState();
    controller = Get.put(AboutPageSettingController(context: context));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.delete<AboutPageSettingController>();
    });
    super.dispose();
  }

  // --- FUTURISTIC INPUT DECORATION ---
  InputDecoration _futuristicInputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
      filled: true,
      fillColor: _surfaceColor, // Seamless integration inside gray cards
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
                  AppHelper.translate('about_setting').toTitleCase(),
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
          // ────────────────────────────────────── BANNER ──────────────────────────────────────
          StaggeredGridTile.fit(
            crossAxisCellCount: 2,
            child: Obx(
              () => _buildImageField(controller.headerImageController, controller.headerImage, label: AppHelper.translate('header_image').toTitleCase()),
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
                  color: _inputBg, // Soft nested background setting apart the sections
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
                        if (controller.sections.isNotEmpty)
                          DynamicButton(
                            onTap: () => controller.deleteSection(sectionIndex),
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
                      items: SectionType.values
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(AppHelper.translate(type).toTitleCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        controller.sectionTypeControllers[sectionIndex].text = value ?? SectionType.flyer;
                        controller.sections[sectionIndex].sectionType = value;
                        controller.sections.refresh();
                      },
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

                    // SECTION SUBTITLE (hidden for logo_strip)
                    if (section.sectionType != SectionType.logoStrip) ...[
                      FormBuilderTextField(
                        name: 'section_subtitle_$sectionIndex',
                        controller: controller.sectionSubtitleControllers[sectionIndex],
                        decoration: _futuristicInputDecoration('${AppHelper.translate('section_subtitle').toTitleCase()}*'),
                        style: const TextStyle(fontSize: 14),
                        validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // SECTION DESCRIPTION (flyer & feature_tab)
                    if (section.sectionType == SectionType.flyer || section.sectionType == SectionType.featureTab) ...[
                      FormBuilderTextField(
                        name: 'section_description_$sectionIndex',
                        controller: controller.sectionDescriptionControllers[sectionIndex],
                        decoration: _futuristicInputDecoration(AppHelper.translate('section_description').toTitleCase()),
                        style: const TextStyle(fontSize: 14),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 24),
                    ],

                    // ─────────────────────── BLOCKS ───────────────────────
                    ...section.blocks?.asMap().entries.map((blockEntry) {
                          final blockIndex = blockEntry.key;
                          final isLogoStrip = section.sectionType == SectionType.logoStrip;
                          final isFeatureTab = section.sectionType == SectionType.featureTab;
                          final isFlyer = section.sectionType == SectionType.flyer;
                          final showImagePosition = isFlyer || isFeatureTab || section.sectionType == SectionType.singleBlock;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: _surfaceColor, // Crisp white card layered inside the gray section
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
                                      '${AppHelper.translate('block').toTitleCase()} #${blockIndex + 1}',
                                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                    if (section.blocks!.isNotEmpty)
                                      DynamicButton(
                                        onTap: () => controller.deleteBlock(sectionIndex, blockIndex),
                                        builder: (isHovered) => const Icon(Remix.delete_bin_line, color: Colors.redAccent, size: 16),
                                        backgroundColor: Colors.redAccent.withOpacity(0.1),
                                        hoverColor: Colors.redAccent.withOpacity(0.2),
                                        padding: const EdgeInsets.all(10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 20),

                                // ICON (feature_tab / flyer)
                                if (isFeatureTab || isFlyer) ...[
                                  _buildMediaField(
                                    label: 'block_icon_${sectionIndex}_$blockIndex',
                                    urlController: controller.blockIconControllers[sectionIndex][blockIndex],
                                    fileImage: controller.blockIconImages[sectionIndex][blockIndex],
                                    fileBytes: controller.blockIconBytes[sectionIndex][blockIndex],
                                    fileName: controller.blockIconFileNames[sectionIndex][blockIndex],
                                    mediaType: controller.blockIconTypes[sectionIndex][blockIndex],
                                    borderRadius: 12,
                                    titleHint: AppHelper.translate('block_icon').toTitleCase(),
                                  ),
                                  const SizedBox(height: 20),

                                  FormBuilderTextField(
                                    name: 'block_label_${sectionIndex}_$blockIndex',
                                    controller: controller.blockLabelControllers[sectionIndex][blockIndex],
                                    decoration: _futuristicInputDecoration('${AppHelper.translate('block_label').toTitleCase()}*'),
                                    style: const TextStyle(fontSize: 14),
                                    validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // MAIN IMAGE
                                _buildMediaField(
                                  label: 'block_image_${sectionIndex}_$blockIndex',
                                  urlController: controller.blockImageControllers[sectionIndex][blockIndex],
                                  fileImage: controller.blockImages[sectionIndex][blockIndex],
                                  fileBytes: controller.blockImageBytes[sectionIndex][blockIndex],
                                  fileName: controller.blockImageFileNames[sectionIndex][blockIndex],
                                  mediaType: controller.blockImageTypes[sectionIndex][blockIndex],
                                  borderRadius: 16,
                                  titleHint: AppHelper.translate('block_image').toTitleCase(),
                                ),
                                const SizedBox(height: 20),

                                // IMAGE POSITION
                                if (showImagePosition) ...[
                                  FormBuilderDropdown<String>(
                                    name: 'block_image_position_${sectionIndex}_$blockIndex',
                                    initialValue: controller.blockImagePositionControllers[sectionIndex][blockIndex].text,
                                    decoration: _futuristicInputDecoration('${AppHelper.translate('image_position').toTitleCase()}*'),
                                    items: ImagePosition.values
                                        .map(
                                          (pos) => DropdownMenuItem(
                                            value: pos.name,
                                            child: Text(AppHelper.translate(pos.name).toTitleCase()),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      controller.blockImagePositionControllers[sectionIndex][blockIndex].text = v ?? 'left';
                                    },
                                    style: const TextStyle(fontSize: 14),
                                    validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // TITLE
                                FormBuilderTextField(
                                  name: 'block_title_${sectionIndex}_$blockIndex',
                                  controller: controller.blockTitleControllers[sectionIndex][blockIndex],
                                  decoration: _futuristicInputDecoration(
                                    isLogoStrip ? '${AppHelper.translate('logo_name').toTitleCase()}*' : '${AppHelper.translate('block_title').toTitleCase()}*',
                                  ),
                                  style: const TextStyle(fontSize: 14),
                                  validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                ),
                                const SizedBox(height: 16),

                                // DESCRIPTION (non-logo, non-feature_tab)
                                if (!isLogoStrip) ...[
                                  FormBuilderTextField(
                                    name: 'block_description_${sectionIndex}_$blockIndex',
                                    controller: controller.blockDescriptionControllers[sectionIndex][blockIndex],
                                    decoration: _futuristicInputDecoration('${AppHelper.translate('block_description').toTitleCase()}*'),
                                    style: const TextStyle(fontSize: 14),
                                    maxLines: 3,
                                    validator: FormBuilderValidators.required(errorText: AppHelper.translate('required')),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList() ??
                        [],

                    // ADD BLOCK
                    const SizedBox(height: 8),
                    if (section.sectionType != SectionType.singleBlock || (section.blocks?.isEmpty ?? true))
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

  // ────────────────────────────────────── BANNER IMAGE FIELD (Tanpa Border) ──────────────────────────────────────
  Widget _buildImageField(RxString urlObs, Rx<XFile?> fileImage, {String? label}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.3),
          ),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: ImageFieldWidget(
            borderRadius: 16,
            width: 120,
            height: 120,
            imageUrl: urlObs.value,
            fileImage: fileImage.value,
            onTap: () => showModalBottom(
              context: context,
              child: ImagePickerSheet(
                cameraTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.camera, context: context, disableCrop: true);
                  if (img != null) {
                    fileImage.value = img;
                    urlObs.value = '';
                  }
                },
                galleryTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.gallery, context: context, disableCrop: true);
                  if (img != null) {
                    fileImage.value = img;
                    urlObs.value = '';
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────── BLOCK MEDIA FIELD (Tanpa Border, Align Kiri) ──────────────────────────────────────
  Widget _buildMediaField({
    required String label,
    required TextEditingController urlController,
    required Rx<XFile?> fileImage,
    required Rx<Uint8List?> fileBytes,
    required Rx<String?> fileName,
    required Rx<MediaType?> mediaType,
    double? borderRadius,
    String? titleHint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (titleHint != null) ...[
          Text(
            titleHint,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.3),
          ),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () => AppModal.show(
              context: context,
              builder: (ctx) => FileOrImagePickerSheet(
                onImagePicked: (img) {
                  fileImage.value = img;
                  fileBytes.value = null;
                  fileName.value = null;
                  urlController.text = '';
                  mediaType.value = MediaType.image;
                },
                onFilePicked: (bytes, name) {
                  fileBytes.value = bytes;
                  fileName.value = name;
                  fileImage.value = null;
                  urlController.text = '';
                  mediaType.value = name.toLowerCase().endsWith('.svg') ? MediaType.svg : MediaType.image;
                },
              ),
              alignment: Alignment.bottomCenter,
            ),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: _bgScaffold, // Sebagai pengganti border
                borderRadius: BorderRadius.circular(borderRadius ?? 16),
              ),
              child: Obx(() {
                final hasLocalFile = fileImage.value != null || fileBytes.value != null;
                final url = urlController.text.trim();
                final type = mediaType.value;

                if (hasLocalFile) {
                  if (fileImage.value != null && !kIsWeb) {
                    return _buildImageWidget(File(fileImage.value!.path), borderRadius);
                  } else if (fileBytes.value != null) {
                    final isSvg = fileName.value?.toLowerCase().endsWith('.svg') == true;
                    return isSvg ? _buildSvgFromBytes(fileBytes.value!, borderRadius) : _buildImageFromBytes(fileBytes.value!, borderRadius);
                  }
                }

                if (url.isNotEmpty) {
                  if (type == MediaType.svg) return _buildSvgNetworkWidget(url, borderRadius);
                  if (type == MediaType.image || !url.toLowerCase().endsWith('.svg')) return _buildImageNetworkWidget(url, borderRadius);
                  if (url.toLowerCase().endsWith('.svg')) return _buildSvgNetworkWidget(url, borderRadius);
                  return _buildImageNetworkWidget(url, borderRadius);
                }

                return Center(child: Icon(Remix.image_add_line, size: 32, color: Colors.grey.shade400));
              }),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────── HELPER WIDGETS ──────────────────────────────────────
  Widget _buildImageWidget(File file, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 16),
    child: Image.file(file, fit: BoxFit.cover, width: 120, height: 120),
  );

  Widget _buildImageFromBytes(Uint8List bytes, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 16),
    child: Image.memory(bytes, fit: BoxFit.cover, width: 120, height: 120),
  );

  Widget _buildSvgFromBytes(Uint8List bytes, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 16),
    child: SvgPicture.memory(
      bytes,
      fit: BoxFit.contain,
      width: 120,
      height: 120,
      placeholderBuilder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );

  Widget _buildImageNetworkWidget(String url, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 16),
    child: Image.network(
      url,
      fit: BoxFit.cover,
      width: 120,
      height: 120,
      errorBuilder: (_, _, _) => const Icon(Icons.broken_image, size: 40),
    ),
  );

  Widget _buildSvgNetworkWidget(String url, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 16),
    child: SvgPicture.network(
      url,
      fit: BoxFit.contain,
      width: 120,
      height: 120,
      placeholderBuilder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );
}
