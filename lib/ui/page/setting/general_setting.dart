import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/setting/general_setting_form_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';

class GeneralSettingForm extends StatefulWidget {
  const GeneralSettingForm({super.key});

  @override
  State<GeneralSettingForm> createState() => _GeneralSettingFormState();
}

class _GeneralSettingFormState extends State<GeneralSettingForm> {
  late GeneralSettingFormController controller;

  // === PASTEL COLOR PALETTE HARMONY ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withOpacity(0.15);

  @override
  void initState() {
    super.initState();
    controller = Get.put(GeneralSettingFormController());
  }

  @override
  void dispose() {
    Get.delete<GeneralSettingFormController>();
    super.dispose();
  }

  // ==========================================
  // WIDGET: FUTURISTIC INPUT FIELD
  // ==========================================
  Widget _futuristicInputField({
    required String title,
    required TextEditingController ctrl,
    IconData? prefixIcon,
    String? hintText,
    int maxLines = 1,
    String? Function(String?)? validator,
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
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hintText ?? 'Enter ${title.toLowerCase()}...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: prefixIcon != null
                ? Padding(
                    padding: EdgeInsets.only(bottom: maxLines > 1 ? (maxLines * 12.0) : 0),
                    child: Icon(prefixIcon, color: Colors.grey.shade400, size: 18),
                  )
                : null,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // WIDGET: FUTURISTIC IMAGE UPLOADER
  // ==========================================
  Widget _buildFuturisticImageUploader() {
    // Diubah menjadi rata kiri (centerLeft) agar sejajar dengan barisan form
    return Align(
      alignment: Alignment.topCenter,
      child: Obx(() {
        final hasImage = controller.logoUrl.value.isNotEmpty || controller.logoImage.value != null;
        return InkWell(
          onTap: () => showModalBottom(
            context: context,
            child: ImagePickerSheet(
              cameraTap: () async {
                Navigator.pop(context);
                final img = await StorageService.getImage(source: ImageSource.camera, context: context, disableCrop: true);
                if (img != null) controller.logoImage.value = img;
              },
              galleryTap: () async {
                Navigator.pop(context);
                final img = await StorageService.getImage(source: ImageSource.gallery, context: context, disableCrop: true);
                if (img != null) controller.logoImage.value = img;
              },
            ),
          ),
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: hasImage ? Colors.transparent : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: hasImage ? _primarySoft.withOpacity(0.5) : Colors.grey.shade200, width: 2),
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: controller.logoImage.value != null ? Image.file(File(controller.logoImage.value!.path), fit: BoxFit.cover) : Image.network(controller.logoUrl.value, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(Remix.image_add_line, color: _primarySoft, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload Logo',
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        );
      }),
    );
  }

  // ==========================================
  // HEADER BUILDER
  // ==========================================
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppHelper.translate('general_setting').toTitleCase(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          'Configure core identities and social presence.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int crossCount = ResponsiveBuilder.isDesktop(context) ? 2 : 1;
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // === HEADER ===
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildHeader(),
          ),
          const SizedBox(height: 20),

          // === FORM CONTENT ===
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: LoadingAnimationWidget());
              }

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                // PERUBAHAN UTAMA: Meratakan kartu ke kiri (topLeft)
                child: Align(
                  alignment: Alignment.topLeft,
                  // Membatasi lebar maksimum KARTU agar tidak melebar jelek
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Container(
                      width: double.infinity, // Ambil ruang selebar 900px
                      margin: const EdgeInsets.only(bottom: 40),
                      padding: EdgeInsets.all(isMobile ? 20 : 30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // === LOGO UPLOADER ===
                            _buildFuturisticImageUploader(),
                            const SizedBox(height: 32),

                            // === GRID FORM ===
                            StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 20,
                              crossAxisSpacing: 20,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: '${AppHelper.translate('name').toTitleCase()}*',
                                    ctrl: controller.nameController,
                                    prefixIcon: Remix.building_line,
                                    validator: MultiValidator([RequiredValidator(errorText: AppHelper.translate('required'))]).call,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: '${AppHelper.translate('email').toTitleCase()}*',
                                    ctrl: controller.emailController,
                                    prefixIcon: Remix.mail_line,
                                    validator: MultiValidator([
                                      RequiredValidator(errorText: AppHelper.translate('required')),
                                      EmailValidator(errorText: AppHelper.translate('invalid_email')),
                                    ]).call,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: '${AppHelper.translate('phone').toTitleCase()}*',
                                    ctrl: controller.phoneController,
                                    prefixIcon: Remix.phone_line,
                                    validator: MultiValidator([RequiredValidator(errorText: AppHelper.translate('required'))]).call,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: '${AppHelper.translate('address').toTitleCase()}*',
                                    ctrl: controller.addressController,
                                    prefixIcon: Remix.map_pin_2_line,
                                    validator: MultiValidator([RequiredValidator(errorText: AppHelper.translate('required'))]).call,
                                  ),
                                ),

                                // Description & Footer
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: crossCount,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('description').toTitleCase(),
                                    ctrl: controller.descriptionController,
                                    prefixIcon: Remix.file_list_3_line,
                                    maxLines: 4,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: crossCount,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('footer').toTitleCase(),
                                    ctrl: controller.footerController,
                                    prefixIcon: Remix.layout_bottom_line,
                                    maxLines: 3,
                                  ),
                                ),

                                // --- SOCIAL LINKS DIVIDER ---
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: crossCount,
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                                    child: Text(
                                      'Social Links',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.5),
                                    ),
                                  ),
                                ),

                                // Social Inputs
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('whatsapp_url').toTitleCase(),
                                    ctrl: controller.whatsappUrlController,
                                    hintText: 'https://wa.me/...',
                                    prefixIcon: Remix.whatsapp_line,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('facebook_url').toTitleCase(),
                                    ctrl: controller.facebookUrlController,
                                    hintText: 'https://facebook.com/...',
                                    prefixIcon: Remix.facebook_box_line,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('instagram_url').toTitleCase(),
                                    ctrl: controller.instagramUrlController,
                                    hintText: 'https://instagram.com/...',
                                    prefixIcon: Remix.instagram_line,
                                  ),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: AppHelper.translate('youtube_url').toTitleCase(),
                                    ctrl: controller.youtubeUrlController,
                                    hintText: 'https://youtube.com/...',
                                    prefixIcon: Remix.youtube_line,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),

                            // === SAVE BUTTON ===
                            SizedBox(
                              width: double.infinity,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: controller.isSaving.value ? null : () => controller.save(context: context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primarySoft,
                                  disabledBackgroundColor: _primarySoft.withOpacity(0.5),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: controller.isSaving.value
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            AppHelper.translate('save').toUpperCase(),
                                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.5),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(Remix.check_line, color: Colors.white, size: 18),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
