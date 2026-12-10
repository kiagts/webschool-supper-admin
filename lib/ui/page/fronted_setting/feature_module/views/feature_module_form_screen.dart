// feature_module_form_screen.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/app_modal.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/file_or_image_picker_sheet.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/feature_module_controller.dart';

class FeatureModuleFormScreen extends StatefulWidget {
  final FeatureModuleModel? module;
  const FeatureModuleFormScreen({super.key, this.module});

  @override
  State<FeatureModuleFormScreen> createState() => _FeatureModuleFormScreenState();
}

class _FeatureModuleFormScreenState extends State<FeatureModuleFormScreen> {
  late FeatureModuleController controller;

  // === CLEAN FUTURISTIC PASTEL PALETTE ===
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withOpacity(0.15);
  final Color _inputBg = const Color(0xFFF9FAFB);

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      FeatureModuleController(
        context: context,
        existingModule: widget.module,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.delete<FeatureModuleController>();
    });
    super.dispose();
  }

  // --- FUTURISTIC INPUT DECORATION ---
  InputDecoration _futuristicInputDecoration(String label, {String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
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
          AppHelper.translate(widget.module == null ? 'add_module' : 'edit_module').toUpperCase(),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: LoadingAnimationWidget());
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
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
                child: _buildForm(),
              ),
            ),
          ),
        );
      }),
    );
  }

  // -----------------------------------------------------------------
  // Form Content
  // -----------------------------------------------------------------
  Widget _buildForm() {
    return FormBuilder(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // === HEADER FORM ===
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Remix.apps_2_line, color: _primarySoft, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Feature Module Details',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    Text(
                      'Configure your application feature modules and layout.',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          StaggeredGrid.count(
            crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            children: [
              // Title
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'title',
                  controller: controller.titleController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration('${AppHelper.translate('title').toTitleCase()}*', hintText: 'e.g. Core Features'),
                  validator: FormBuilderValidators.required(),
                ),
              ),

              // Label
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'label',
                  controller: controller.labelController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration('${AppHelper.translate('label').toTitleCase()}*', hintText: 'e.g. Highlights'),
                  validator: FormBuilderValidators.required(),
                ),
              ),

              // ── SLUG FIELD ──
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: Obx(() {
                  final isManual = controller.slugManuallyEdited.value;
                  return FormBuilderTextField(
                    name: 'slug',
                    controller: controller.slugController,
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                    decoration: _futuristicInputDecoration(
                      '${AppHelper.translate('slug').toTitleCase()}*',
                      hintText: isManual ? AppHelper.translate('slug_manual_edit') : AppHelper.translate('slug_auto_generated'),
                      suffixIcon: isManual ? const Icon(Remix.edit_line, color: Colors.grey, size: 18) : const Icon(Remix.magic_line, color: Colors.green, size: 18),
                    ),
                    onChanged: (val) {
                      if (!controller.slugManuallyEdited.value) {
                        controller.slugManuallyEdited.value = true;
                      }
                    },
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.match(
                        RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$'),
                        errorText: AppHelper.translate('slug_invalid_chars'),
                      ),
                    ]),
                  );
                }),
              ),

              // Icon Media
              StaggeredGridTile.fit(
                crossAxisCellCount: 1,
                child: _buildMediaField(
                  label: AppHelper.translate('icon_media').toTitleCase(),
                  urlController: controller.iconMediaUrlController,
                  fileImage: controller.iconMediaFile,
                  fileBytes: controller.iconMediaBytes,
                  fileName: controller.iconMediaFileName,
                  mediaType: controller.iconMediaType,
                ),
              ),

              // Background Media
              StaggeredGridTile.fit(
                crossAxisCellCount: 1,
                child: _buildMediaField(
                  label: AppHelper.translate('media').toTitleCase(),
                  urlController: controller.mediaUrlController,
                  fileImage: controller.mediaFile,
                  fileBytes: controller.mediaFileBytes,
                  fileName: controller.mediaFileName,
                  mediaType: controller.mediaFileType,
                ),
              ),

              // Description
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'description',
                  controller: controller.descriptionController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration(AppHelper.translate('description').toTitleCase()),
                  maxLines: 4,
                ),
              ),

              // Order
              StaggeredGridTile.fit(
                crossAxisCellCount: 1,
                child: FormBuilderTextField(
                  name: 'order',
                  controller: controller.orderController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration(
                    '${AppHelper.translate('order').toTitleCase()}*',
                    hintText: AppHelper.translate('order'),
                    suffixIcon: const Icon(Remix.edit_line, color: Colors.grey, size: 18),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.numeric(errorText: AppHelper.translate('order_must_be_number')),
                    FormBuilderValidators.min(1, errorText: AppHelper.translate('order_must_be_positive')),
                  ]),
                ),
              ),

              // Video Headers Divider
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Text(
                    'Video Configuration',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.5),
                  ),
                ),
              ),

              // Video Title
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'video_title',
                  controller: controller.videoTitleController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration(AppHelper.translate('video_title').toTitleCase()),
                ),
              ),

              // Video Description
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'video_description',
                  controller: controller.videoDescriptionController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration(AppHelper.translate('video_description').toTitleCase()),
                  maxLines: 3,
                ),
              ),

              // Video URL
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: FormBuilderTextField(
                  name: 'video_url',
                  controller: controller.videoUrlController,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                  decoration: _futuristicInputDecoration(AppHelper.translate('video_url').toTitleCase(), hintText: 'https://...'),
                ),
              ),

              // Features Divider
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dynamic Features',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.5),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          '${controller.features.length} ${AppHelper.translate('features').toLowerCase()}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _primarySoft),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Features List
              ...controller.features.asMap().entries.map((entry) {
                final i = entry.key;
                return StaggeredGridTile.fit(
                  crossAxisCellCount: 2,
                  child: _buildFeatureCard(i),
                );
              }),

              // Add Feature
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: Center(
                  child: DynamicButton(
                    onTap: controller.addFeature,
                    builder: (_) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Remix.add_line, color: _primarySoft, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          AppHelper.translate('add_feature').toTitleCase(),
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
              ),

              // Save Action
              StaggeredGridTile.fit(
                crossAxisCellCount: 2,
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: DynamicButton(
                      isLoading: controller.isSaving.value,
                      onTap: controller.save,
                      builder: (_) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Remix.save_line, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            AppHelper.translate('save').toUpperCase(),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 1.0),
                          ),
                        ],
                      ),
                      backgroundColor: _primarySoft,
                      hoverColor: _primarySoft.withOpacity(0.85),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------
  // Media Field (Reusable & Futuristic)
  // -----------------------------------------------------------------
  Widget _buildMediaField({
    required String label,
    required TextEditingController urlController,
    required Rx<XFile?> fileImage,
    required Rx<Uint8List?> fileBytes,
    required Rx<String?> fileName,
    required Rx<MediaType?> mediaType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => AppModal.show(
            context: context,
            builder: (_) => FileOrImagePickerSheet(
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
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: _inputBg,
              borderRadius: BorderRadius.circular(12),
              // No hash border, using soft background color
            ),
            child: Obx(() {
              final hasLocalFile = fileImage.value != null || fileBytes.value != null;
              final url = urlController.text.trim();
              final type = mediaType.value;

              if (hasLocalFile) {
                if (fileImage.value != null && !kIsWeb) {
                  return _buildImageWidget(File(fileImage.value!.path));
                } else if (fileBytes.value != null) {
                  final isSvg = fileName.value?.toLowerCase().endsWith('.svg') == true;
                  return isSvg ? _buildSvgFromBytes(fileBytes.value!) : _buildImageFromBytes(fileBytes.value!);
                }
              }

              if (url.isNotEmpty) {
                if (type == MediaType.svg || url.toLowerCase().endsWith('.svg')) {
                  return _buildSvgNetworkWidget(url);
                }
                return _buildImageNetworkWidget(url);
              }

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Remix.image_add_line, size: 28, color: Colors.grey.shade400),
                  const SizedBox(height: 6),
                  Text(
                    'Upload',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  // -----------------------------------------------------------------
  // Helper Media Widgets
  // -----------------------------------------------------------------
  Widget _buildImageWidget(File file) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.file(file, fit: BoxFit.cover, width: 110, height: 110),
  );

  Widget _buildImageFromBytes(Uint8List bytes) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.memory(bytes, fit: BoxFit.cover, width: 110, height: 110),
  );

  Widget _buildSvgFromBytes(Uint8List bytes) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SvgPicture.memory(
      bytes,
      fit: BoxFit.contain,
      width: 110,
      height: 110,
      placeholderBuilder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );

  Widget _buildImageNetworkWidget(String url) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: ImageWidget(
      imageUrl: url,
      width: 110,
      height: 110,
    ),
  );

  Widget _buildSvgNetworkWidget(String url) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: SvgPicture.network(
      url,
      fit: BoxFit.contain,
      width: 110,
      height: 110,
      placeholderBuilder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );

  // -----------------------------------------------------------------
  // Feature Card (Soft Flat Style)
  // -----------------------------------------------------------------
  Widget _buildFeatureCard(int index) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _inputBg, // Soft nested background setting apart the features
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppHelper.translate('feature').toTitleCase()} ${index + 1}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              if (controller.features.length > 1)
                DynamicButton(
                  onTap: () => controller.removeFeature(index),
                  builder: (_) => Row(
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
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  borderRadius: BorderRadius.circular(8),
                ),
            ],
          ),
          const SizedBox(height: 20),

          _buildMediaField(
            label: AppHelper.translate('icon_svg').toTitleCase(),
            urlController: controller.featureIconControllers[index],
            fileImage: controller.featureIconFiles[index],
            fileBytes: controller.featureIconBytes[index],
            fileName: controller.featureIconFileNames[index],
            mediaType: controller.featureIconTypes[index],
          ),
          const SizedBox(height: 16),

          FormBuilderTextField(
            name: 'feature_title_$index',
            controller: controller.featureTitleControllers[index],
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            decoration: _futuristicInputDecoration(
              '${AppHelper.translate('title').toTitleCase()}*',
            ),
            validator: FormBuilderValidators.required(),
          ),
          const SizedBox(height: 16),

          FormBuilderTextField(
            name: 'feature_desc_$index',
            controller: controller.featureDescControllers[index],
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            decoration: _futuristicInputDecoration(
              '${AppHelper.translate('description').toTitleCase()}*',
            ),
            maxLines: 3,
            validator: FormBuilderValidators.required(),
          ),
        ],
      ),
    );
  }
}
