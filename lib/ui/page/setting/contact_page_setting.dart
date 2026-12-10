import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/setting/contact_page_setting_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/sheet/image_picker_sheet.dart';
import 'package:teraschool/utility/color_scheme.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/app_modal.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/image_field_widget.dart';

import '../../../utility/text_style.dart';

class ContactSettingScreen extends StatefulWidget {
  const ContactSettingScreen({super.key});

  @override
  State<ContactSettingScreen> createState() => _ContactSettingScreenState();
}

class _ContactSettingScreenState extends State<ContactSettingScreen> {
  late ContactPageSettingController controller;

  // === TEMA FUTURISTIC & SMOOTH ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF); // Biru soft menyesuaikan General Setting
  final Color _surfaceColor = Colors.white;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ContactPageSettingController());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.delete<ContactPageSettingController>();
    });
    super.dispose();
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
                  AppHelper.translate('contact_setting').toTitleCase(),
                  style: body(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Layout Constraint (Compact & Left Aligned seperti General Setting)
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
                      // Smooth shadow, no hash borders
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
    () => StaggeredGrid.count(
      crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1,
      crossAxisSpacing: 24,
      mainAxisSpacing: 24,
      children: [
        StaggeredGridTile.fit(
          crossAxisCellCount: 2,
          child: _buildImageField(
            label: AppHelper.translate('header_image').toTitleCase(),
            urlController: controller.headerImageController,
            fileImage: controller.headerImage,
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
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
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
  );

  // MENGGUNAKAN FUNGSI ASLI ANDA (Hanya disesuaikan radius & alignmentnya)
  Widget _buildImageField({
    required String label,
    required TextEditingController urlController,
    required Rx<XFile?> fileImage,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.3),
      ),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerLeft, // Dibuat rata kiri agar rapi
        child: ImageFieldWidget(
          imageUrl: urlController.text,
          fileImage: fileImage.value,
          width: 120,
          height: 120,
          borderRadius: 16, // Radius diperhalus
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
