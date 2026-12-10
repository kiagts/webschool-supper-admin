// school_form_page.dart
import 'dart:io';
// 🔹 IMPORT kIsWeb UNTUK PENGECEKAN PLATFORM WEB
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_form_controller.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';
import 'package:teraschool/widget/dropdown_search_field_widget.dart';

class SchoolFormPage extends StatefulWidget {
  final SchoolModel? school;
  const SchoolFormPage({super.key, this.school});

  @override
  State<SchoolFormPage> createState() => _SchoolFormPageState();
}

class _SchoolFormPageState extends State<SchoolFormPage> {
  late SchoolFormController controller;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _dangerSoft = const Color(0xFFE56A63);

  @override
  void initState() {
    super.initState();
    controller = Get.put(SchoolFormController(schoolData: widget.school));
  }

  @override
  void dispose() {
    Get.delete<SchoolFormController>();
    super.dispose();
  }

  // === WIDGET: RESPONSIVE ROW/COLUMN WRAPPER ===
  Widget _buildResponsiveLayout({
    required Widget child1,
    required Widget child2,
    int flex1 = 1,
    int flex2 = 1,
  }) {
    bool isMobile = MediaQuery.of(context).size.width < 650;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          child1,
          const SizedBox(height: 20),
          child2,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: flex1, child: child1),
        const SizedBox(width: 16),
        Expanded(flex: flex2, child: child2),
      ],
    );
  }

  // === WIDGET: FUTURISTIC INPUT FIELD ===
  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, bool isRequired = true, int maxLines = 1, Widget? suffixIcon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
            ),
            if (isRequired) Text(' *', style: TextStyle(color: _dangerSoft, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          maxLines: maxLines,
          style: AppDecoration.inputTextStyle(context),
          validator: (isRequired ? MultiValidator([RequiredValidator(errorText: 'Required')]) : MultiValidator([])).call,
          decoration:
              AppDecoration.customInputDecoration(
                context,
                hintText: 'Enter $title...',
                borderRadius: 8,
                bgColor: const Color(0xFFF9FAFB),
                suffixIcon: suffixIcon,
              ).copyWith(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
        ),
      ],
    );
  }

  // === WIDGET: FUTURISTIC DROPDOWN ===
  Widget _futuristicDropdown(String title, Rxn<String> selectedValue, List<DropdownMenuItem<String>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
            ),
            Text(' *', style: TextStyle(color: _dangerSoft, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: selectedValue.value,
          style: AppDecoration.inputTextStyle(context),
          icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade400, size: 18),
          decoration:
              AppDecoration.customInputDecoration(
                context,
                hintText: 'Select $title...',
                borderRadius: 8,
                bgColor: const Color(0xFFF9FAFB),
              ).copyWith(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.transparent),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _primarySoft, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _dangerSoft, width: 1.0),
                ),
              ),
          items: items,
          onChanged: (v) => selectedValue.value = v,
          validator: (v) => v == null ? 'Required' : null,
        ),
      ],
    );
  }

  // === WIDGET: FUTURISTIC IMAGE UPLOADER ===
  Widget _buildImageUploader(String title, TextEditingController urlController, Rx<XFile?> fileImage, {bool isWide = false}) {
    return Obx(() {
      final hasImage = urlController.text.isNotEmpty || fileImage.value != null;
      return Column(
        children: [
          InkWell(
            onTap: () => showModalBottom(
              context: context,
              child: ImagePickerSheet(
                cameraTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.camera, context: context, disableCrop: true);
                  if (img != null) fileImage.value = img;
                },
                galleryTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.gallery, context: context, disableCrop: true);
                  if (img != null) fileImage.value = img;
                },
              ),
            ),
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isWide ? 200 : 100,
              height: 100,
              decoration: BoxDecoration(
                color: hasImage ? Colors.transparent : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: hasImage ? _primarySoft.withValues(alpha: 0.5) : Colors.grey.shade200, width: 1.5),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      // 🔹 PERBAIKAN LOGIKA GAMBAR WEB VS MOBILE DI SINI
                      child: fileImage.value != null ? (kIsWeb ? Image.network(fileImage.value!.path, fit: BoxFit.cover) : Image.file(File(fileImage.value!.path), fit: BoxFit.cover)) : Image.network(urlController.text, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Remix.camera_lens_line, color: Colors.grey.shade400, size: 24),
                        const SizedBox(height: 6),
                        Text(
                          isWide ? 'Upload Text Logo' : 'Upload Logo',
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
          ),
        ],
      );
    });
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
          widget.school == null ? 'CREATE SCHOOL' : 'EDIT SCHOOL',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator(color: _primarySoft));
        }

        return Form(
          key: controller.formKey,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                physics: const BouncingScrollPhysics(),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 40),
                  padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 32 : 20),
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
                            child: Icon(Remix.building_4_line, color: _primarySoft, size: 20),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'School Configuration',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                Text('Setup basic information, logo, and domains.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // === LOGO UPLOADS ===
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 32,
                          runSpacing: 20,
                          children: [
                            _buildImageUploader('Main Icon', controller.logoController, controller.logoImage),
                            _buildImageUploader('Text/Wide Logo', controller.textLogoController, controller.textLogoImage, isWide: true),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                      Divider(color: Colors.grey.shade100, height: 1),
                      const SizedBox(height: 32),

                      // === IDENTIFICATION ROW ===
                      _buildResponsiveLayout(
                        flex1: 5,
                        flex2: 4,
                        child1: _futuristicInputField('School Name', controller.nameController),
                        child2: _futuristicInputField(
                          'Institution Code',
                          controller.institutionCodeController,
                          suffixIcon: Obx(
                            () => controller.isInstitutionIdChecking.value
                                ? Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: SizedBox(width: 10, height: 10, child: CircularProgressIndicator(color: _primarySoft, strokeWidth: 2)),
                                  )
                                : (controller.institutionIdValidationMessage.value.isEmpty && !controller.isInstitutionIdAvailable.value)
                                ? const SizedBox()
                                : Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Icon(
                                      controller.isInstitutionIdAvailable.value ? Remix.checkbox_circle_fill : Remix.close_circle_fill,
                                      color: controller.isInstitutionIdAvailable.value ? _successSoft : _dangerSoft,
                                      size: 18,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // === DOMAIN & EMAIL ROW ===
                      _buildResponsiveLayout(
                        child1: _futuristicInputField(
                          'Domain Address',
                          controller.domainController,
                          suffixIcon: Obx(
                            () => controller.isDomainChecking.value
                                ? Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: SizedBox(width: 10, height: 10, child: CircularProgressIndicator(color: _primarySoft, strokeWidth: 2)),
                                  )
                                : (controller.domainValidationMessage.value.isEmpty && !controller.isDomainAvailable.value)
                                ? const SizedBox()
                                : Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Icon(
                                      controller.isDomainAvailable.value ? Remix.checkbox_circle_fill : Remix.close_circle_fill,
                                      color: controller.isDomainAvailable.value ? _successSoft : _dangerSoft,
                                      size: 18,
                                    ),
                                  ),
                          ),
                        ),
                        child2: _futuristicInputField('Email Address', controller.emailController, type: TextInputType.emailAddress),
                      ),
                      const SizedBox(height: 20),

                      // === PHONE & RUNNING YEAR ROW ===
                      _buildResponsiveLayout(
                        child1: _futuristicInputField('Phone Number', controller.phoneController, type: TextInputType.phone),
                        child2: _futuristicDropdown('Running Year', controller.selectedRunningYear, controller.runningYears.map((y) => DropdownMenuItem(value: y, child: Text(y))).toList()),
                      ),
                      const SizedBox(height: 20),

                      // === ADDRESS & DESC ===
                      _futuristicInputField('Full Address', controller.addressController),
                      const SizedBox(height: 20),
                      _futuristicInputField('Description', controller.descriptionController, maxLines: 3, isRequired: false),
                      const SizedBox(height: 20),

                      // === RELATIONS (AGENCY FILTERABLE) ===
                      Obx(() {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Assigned Agency',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
                                ),
                                Text(' *', style: TextStyle(color: _dangerSoft, fontSize: 12)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            DropdownSearchFieldWidget<AgencyModel>(
                              hideLabel: true,
                              labelText: 'Assigned Agency',
                              hintText: 'Select Assigned Agency...',
                              selectedValue: controller.agencies.firstWhereOrNull((a) => a.id == controller.selectedAgencyId.value),
                              asyncItems: (filter) async {
                                if (filter.isEmpty) return controller.agencies;
                                return controller.agencies.where((a) => (a.name ?? '').toLowerCase().contains(filter.toLowerCase())).toList();
                              },
                              itemAsString: (AgencyModel agency) => agency.name ?? 'Unknown',
                              compareFn: (AgencyModel a, AgencyModel b) => a.id == b.id,
                              onChanged: (AgencyModel? agency) {
                                controller.selectedAgencyId.value = agency?.id;
                              },
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 20),

                      // === API KEYS ROW ===
                      _buildResponsiveLayout(
                        child1: _futuristicInputField('GPT API Key (Optional)', controller.gptApiKeyController, isRequired: false),
                        child2: _futuristicInputField('Pexels API Key (Optional)', controller.pexelApiKeyController, isRequired: false),
                      ),

                      const SizedBox(height: 40),

                      // === ACTION BUTTON ===
                      SizedBox(
                        width: double.infinity,
                        height: 45,
                        child: Obx(() {
                          bool disableSave =
                              controller.isDomainChecking.value || (!controller.isDomainAvailable.value && controller.domainController.text.isNotEmpty) || controller.isInstitutionIdChecking.value || (!controller.isInstitutionIdAvailable.value && controller.institutionCodeController.text.isNotEmpty);

                          return DynamicButton(
                            onTap: disableSave ? null : () => controller.save(context: context),
                            backgroundColor: disableSave ? Colors.grey.shade400 : _primarySoft,
                            hoverColor: disableSave ? Colors.grey.shade400 : _primarySoft.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(8),
                            isLoading: controller.isSaving.value,
                            builder: (isHovered) {
                              return const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'SAVE SCHOOL',
                                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Remix.arrow_right_up_line, color: Colors.white, size: 16),
                                ],
                              );
                            },
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
