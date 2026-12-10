// agency_form_page.dart
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/agency/agency_form_controller.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';

class AgencyFormPage extends StatefulWidget {
  final AgencyModel? agency;
  const AgencyFormPage({super.key, this.agency});

  @override
  State<AgencyFormPage> createState() => _AgencyFormPageState();
}

class _AgencyFormPageState extends State<AgencyFormPage> {
  late AgencyFormController controller;

  // Clean Futuristic Pastel Palette (Seragam dengan Package)
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15);
  final Color _successSoft = const Color(0xFF23C16B);

  @override
  void initState() {
    super.initState();
    controller = Get.put(AgencyFormController(agencyData: widget.agency));
  }

  @override
  void dispose() {
    super.dispose();
    Get.delete<AgencyFormController>();
  }

  // === WIDGET: FUTURISTIC INPUT FIELD ===
  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 45, // TINGGI PASTI 45px
          child: TextFormField(
            controller: ctrl,
            keyboardType: type,
            style: AppDecoration.inputTextStyle(context),
            validator: MultiValidator([RequiredValidator(errorText: 'Required')]).call,
            decoration:
                AppDecoration.customInputDecoration(
                  context,
                  hintText: 'Enter $title...',
                  borderRadius: 8,
                  bgColor: const Color(0xFFF9FAFB),
                ).copyWith(
                  isDense: true,
                ),
          ),
        ),
      ],
    );
  }

  // === WIDGET: FUTURISTIC IMAGE UPLOADER ===
  Widget _buildFuturisticImageUploader() {
    return Center(
      child: Obx(() {
        final hasImage = controller.imageUrl.value.isNotEmpty || controller.fileImage.value != null;
        return InkWell(
          onTap: () => showModalBottom(
            context: context,
            child: ImagePickerSheet(
              cameraTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.camera, context: context);
                if (getImage != null) controller.fileImage.value = getImage;
              },
              galleryTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.gallery, context: context);
                if (getImage != null) controller.fileImage.value = getImage;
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
              borderRadius: BorderRadius.circular(24), // Squircle Shape
              border: Border.all(color: hasImage ? _primarySoft.withValues(alpha: 0.5) : Colors.grey.shade200, width: 2),
              boxShadow: hasImage ? [BoxShadow(color: _accentGlow, blurRadius: 20, offset: const Offset(0, 8))] : [],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: controller.fileImage.value != null ? Image.file(File(controller.fileImage.value!.path), fit: BoxFit.cover) : Image.network(controller.imageUrl.value, fit: BoxFit.cover),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Remix.camera_lens_line, color: _primarySoft, size: 24),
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
          widget.agency == null ? 'CREATE AGENCY' : 'EDIT AGENCY',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // Sedikit lebih sempit dari Package karena isinya lebih sedikit
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              physics: const BouncingScrollPhysics(),
              child: Container(
                margin: const EdgeInsets.only(bottom: 40),
                padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 24 : 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10)),
                  ],
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === HEADER FORM ===
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Remix.store_2_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Agency Details',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text('Register and configure new agency data.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    _buildFuturisticImageUploader(),
                    const SizedBox(height: 32),

                    // === INPUT FIELDS ===
                    _futuristicInputField('Agency Name', controller.nameController),
                    const SizedBox(height: 24),

                    // Elegant Registered Switch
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
                              Icon(Remix.ri_verified_badge_fill, color: _successSoft, size: 18),
                              const SizedBox(width: 10),
                              const Text(
                                'Registered Agency',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                              ),
                            ],
                          ),
                          Obx(
                            () => CupertinoSwitch(
                              activeTrackColor: _successSoft,
                              value: controller.registered.value,
                              onChanged: (v) => controller.registered.value = v,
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
                        onTap: () => controller.save(context: context),
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        isLoading: controller.isLoading.value,
                        builder: (isHovered) {
                          return const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'SAVE AGENCY',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                              ),
                              SizedBox(width: 8),
                              Icon(Remix.arrow_right_up_line, color: Colors.white, size: 16),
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
}
