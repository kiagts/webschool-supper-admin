// school_registration_page.dart
import 'dart:io';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:flutter/services.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_registration_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/ui/frontend/text_style.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';

class SchoolRegistrationPage extends StatefulWidget {
  const SchoolRegistrationPage({super.key});

  @override
  State<SchoolRegistrationPage> createState() => _SchoolRegistrationPageState();
}

class _SchoolRegistrationPageState extends State<SchoolRegistrationPage> {
  late SchoolRegistrationController controller;

  // Modern Minimalist Palette
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _dangerSoft = const Color(0xFFE56A63);
  final Color _warningSoft = const Color(0xFFF5A623);

  @override
  void initState() {
    super.initState();
    controller = Get.put(SchoolRegistrationController());
  }

  @override
  void dispose() {
    Get.delete<SchoolRegistrationController>();
    super.dispose();
  }

  Widget _buildResponsiveLayout({required Widget child1, required Widget child2}) {
    bool isMobile = MediaQuery.of(context).size.width < 650;
    if (isMobile) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [child1, const SizedBox(height: 16), child2]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: child1),
        const SizedBox(width: 16),
        Expanded(child: child2),
      ],
    );
  }

  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, bool isRequired = true, bool obscureText = false, int maxLines = 1, Widget? suffixIcon, String? hintText, List<TextInputFormatter>? inputFormatters}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.2),
            ),
            if (isRequired) Text(' *', style: TextStyle(color: _dangerSoft, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          obscureText: obscureText,
          maxLines: maxLines,
          inputFormatters: inputFormatters,
          style: AppDecoration.inputTextStyle(context),
          validator: (isRequired ? MultiValidator([RequiredValidator(errorText: 'Required')]) : MultiValidator([])).call,
          decoration:
              AppDecoration.customInputDecoration(
                context,
                hintText: hintText ?? 'Enter $title...',
                borderRadius: 8,
                bgColor: const Color(0xFFF9FAFB),
                suffixIcon: suffixIcon,
              ).copyWith(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: _primarySoft),
                ),
              ),
        ),
      ],
    );
  }

  Widget _buildImageUploader(String title, Rx<XFile?> rxFile, IconData icon) {
    return Obx(() {
      final hasImage = rxFile.value != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => showModalBottom(
              context: context,
              child: ImagePickerSheet(
                cameraTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.camera, context: context, disableCrop: true);
                  if (img != null) rxFile.value = img;
                },
                galleryTap: () async {
                  Navigator.pop(context);
                  final img = await StorageService.getImage(source: ImageSource.gallery, context: context, disableCrop: true);
                  if (img != null) rxFile.value = img;
                },
              ),
            ),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: hasImage ? _primarySoft : Colors.grey.shade200, width: 1.5),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(File(rxFile.value!.path), fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, color: Colors.grey.shade400, size: 20),
                        const SizedBox(height: 4),
                        Text(
                          'Logo',
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildFilePicker() {
    return Obx(() {
      final hasFile = controller.supportingDocumentFile.value != null;
      final fileName = hasFile ? controller.supportingDocumentFile.value!.name : '';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Supporting Document (Optional)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700, letterSpacing: 0.2),
              ),
            ],
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: controller.pickSupportingDocument,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: hasFile ? _primarySoft : Colors.grey.shade200, width: 1.5),
              ),
              child: Row(
                children: [
                  Icon(hasFile ? Remix.ri_file_check_line : Remix.folder_upload_line, color: hasFile ? _primarySoft : Colors.grey.shade400, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasFile ? fileName : 'Select PDF, DOCX, or Image file...',
                      style: TextStyle(fontSize: 13, color: hasFile ? Colors.black87 : Colors.grey.shade500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasFile)
                    InkWell(
                      onTap: () => controller.supportingDocumentFile.value = null,
                      child: Icon(Remix.close_circle_fill, color: Colors.grey.shade400, size: 18),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  // === BREADCRUMB FRONTEND ===
  Widget _buildBreadcrumb(bool isDesktop) {
    return Row(
      children: [
        InkWell(
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () => context.go(Url.home),
          child: Text(
            AppHelper.translate('home').toTitleCase(),
            style: bodySemiBold(color: Colors.grey, fontSize: 16),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          'Partnership Portal',
          style: bodySemiBold(fontSize: 16),
        ),
      ],
    );
  }

  // === SIMPLE TABS ===
  Widget _buildSimpleTabs() {
    return Obx(
      () => Row(
        children: [
          _tabItem('New Registration', false),
          const SizedBox(width: 32),
          _tabItem('Check Status', true),
        ],
      ),
    );
  }

  Widget _tabItem(String title, bool isStatus) {
    bool isActive = controller.isStatusTab.value == isStatus;
    return InkWell(
      onTap: () => controller.isStatusTab.value = isStatus,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? Colors.black87 : Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 2,
            width: isActive ? 24 : 0,
            decoration: BoxDecoration(
              color: isActive ? _primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  // === STEP 1: SCHOOL INFO ===
  Widget _buildStep1() {
    return Column(
      key: const ValueKey('step1'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImageUploader('School Logo', controller.logoImage, Remix.image_add_line),
        const SizedBox(height: 20),
        _futuristicInputField('School Name', controller.schoolNameController, hintText: 'e.g. SMA Nusantara'),
        const SizedBox(height: 16),

        // NPSN & Subdomain DIBUAT FULL WIDTH BERURUTAN (Tidak berjejer lagi)
        _futuristicInputField(
          'NPSN (Institution ID)',
          controller.institutionCodeController,
          hintText: 'e.g. 10123456',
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
                    child: Icon(controller.isInstitutionIdAvailable.value ? Remix.checkbox_circle_fill : Remix.close_circle_fill, color: controller.isInstitutionIdAvailable.value ? _successSoft : _dangerSoft, size: 18),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        _futuristicInputField(
          'School Subdomain',
          controller.domainController,
          hintText: 'sekolahnusa',
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]'))],
          suffixIcon: Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 14.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '.eduos.id',
                    style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(width: 8),
                  if (controller.isDomainChecking.value)
                    SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: _primarySoft, strokeWidth: 2))
                  else if (controller.domainValidationMessage.value.isNotEmpty)
                    Icon(controller.isDomainAvailable.value ? Remix.checkbox_circle_fill : Remix.close_circle_fill, color: controller.isDomainAvailable.value ? _successSoft : _dangerSoft, size: 18),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),
        _futuristicInputField('Full Address', controller.addressController, maxLines: 2),
        const SizedBox(height: 16),
        _buildFilePicker(),
      ],
    );
  }

  // === STEP 2: CONTACT PERSON ===
  Widget _buildStep2() {
    return Column(
      key: const ValueKey('step2'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _futuristicInputField('Contact Person Name', controller.contactPersonNameController, hintText: 'Full Name'),
        const SizedBox(height: 16),
        _buildResponsiveLayout(
          child1: _futuristicInputField('Contact Email', controller.contactEmailController, type: TextInputType.emailAddress, hintText: 'contact@domain.com'),
          child2: _futuristicInputField('Phone Number', controller.contactPhoneController, type: TextInputType.phone, hintText: 'e.g. 081234567890'),
        ),
        const SizedBox(height: 16),
        _futuristicInputField('WhatsApp Number (Optional)', controller.whatsappNumberController, type: TextInputType.phone, isRequired: false, hintText: 'e.g. 081234567890'),
        const SizedBox(height: 16),
        _futuristicInputField('Message to Admin (Optional)', controller.applicantMessageController, maxLines: 3, isRequired: false, hintText: 'Describe your school or special requests...'),
      ],
    );
  }

  // === STEP 3: ADMIN CREDENTIALS ===
  Widget _buildStep3() {
    return Column(
      key: const ValueKey('step3'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _futuristicInputField('Admin Email', controller.adminEmailController, type: TextInputType.emailAddress, hintText: 'admin@school.com'),
        const SizedBox(height: 16),
        Obx(
          () => _futuristicInputField(
            'Admin Password',
            controller.adminPasswordController,
            obscureText: !controller.isPasswordVisible.value,
            hintText: 'Minimum 6 characters',
            suffixIcon: IconButton(
              icon: Icon(controller.isPasswordVisible.value ? Remix.eye_line : Remix.eye_off_line, color: Colors.grey.shade500, size: 18),
              onPressed: () => controller.isPasswordVisible.toggle(),
            ),
          ),
        ),
      ],
    );
  }

  // === TAB 2: CHECK STATUS ===
  Widget _buildCheckStatusTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Enter your NPSN and Subdomain to check the approval status of your SaaS instance.', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        const SizedBox(height: 24),

        // NPSN & Subdomain DIBUAT FULL WIDTH BERURUTAN (Tidak berjejer lagi)
        _futuristicInputField('NPSN (Institution ID)', controller.checkNpsnController, hintText: 'e.g. 10123456'),
        const SizedBox(height: 16),
        _futuristicInputField(
          'School Subdomain',
          controller.checkDomainController,
          hintText: 'sekolahnusa',
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]'))],
          suffixIcon: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Text(
              '.eduos.id',
              style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ),

        const SizedBox(height: 24),
        SizedBox(
          width: 200,
          height: 45,
          child: Obx(
            () => DynamicButton(
              onTap: () => controller.checkRegistrationStatus(),
              backgroundColor: _primarySoft,
              hoverColor: _primarySoft.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(8),
              isLoading: controller.checkStatusLoading.value,
              builder: (isHovered) => const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'CHECK STATUS',
                    style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.0),
                  ),
                  SizedBox(width: 8),
                  Icon(Remix.search_line, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Obx(() {
          if (controller.checkStatusError.value.isNotEmpty) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _dangerSoft.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _dangerSoft.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(Remix.error_warning_line, color: _dangerSoft, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(controller.checkStatusError.value, style: TextStyle(color: _dangerSoft, fontSize: 13)),
                  ),
                ],
              ),
            );
          }
          if (controller.checkStatusResult.value != null) {
            final result = controller.checkStatusResult.value!;
            Color statusColor = result.status == 'approved' ? _successSoft : (result.status == 'rejected' ? _dangerSoft : _warningSoft);
            IconData statusIcon = result.status == 'approved' ? Remix.checkbox_circle_fill : (result.status == 'rejected' ? Remix.close_circle_fill : Remix.time_fill);

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.schoolName ?? 'Unknown School', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(result.domain ?? '', style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            Icon(statusIcon, color: statusColor, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              (result.status ?? 'Pending').toUpperCase(),
                              style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (result.status == 'rejected' && result.rejectionReason != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: _dangerSoft.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Remix.chat_1_line, color: _dangerSoft, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text('Reason: ${result.rejectionReason}', style: TextStyle(fontSize: 12, color: _dangerSoft)),
                          ),
                        ],
                      ),
                    ),
                  ] else if (result.status == 'pending') ...[
                    const SizedBox(height: 16),
                    Text('Your registration is currently under review by our team. We will notify you via email shortly.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.5)),
                  ],
                ],
              ),
            );
          }
          return const SizedBox();
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBuilder.isDesktop(context);

    return Container(
      constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 300),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? desktopContentPadding : kSpacing,
        vertical: isDesktop ? 50 : 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BREADCRUMB
          _buildBreadcrumb(isDesktop),
          const SizedBox(height: 40),

          // MAIN ALIGNMENT
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SIMPLE TAB
                  _buildSimpleTabs(),
                  const SizedBox(height: 40),

                  // CONTENT RENDERER
                  Obx(() {
                    if (controller.isStatusTab.value) return _buildCheckStatusTab();

                    // === WIZARD FORM (Tab 1) ===
                    return Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // STEP INDICATOR (Thin and Minimal)
                          Row(
                            children: List.generate(3, (index) {
                              bool isActive = controller.currentStep.value >= index;
                              return Expanded(
                                child: Container(
                                  margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                                  height: 3,
                                  decoration: BoxDecoration(color: isActive ? _primarySoft : Colors.grey.shade200, borderRadius: BorderRadius.circular(2)),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 32),

                          // HEADER JUDUL STEP
                          Text(
                            controller.currentStep.value == 0
                                ? 'School Information'
                                : controller.currentStep.value == 1
                                ? 'Contact Person Details'
                                : 'Superadmin Credentials',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 24),

                          // ANIMATED WIZARD CONTENT
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            transitionBuilder: (child, animation) => FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(begin: const Offset(0.02, 0), end: Offset.zero).animate(animation),
                                child: child,
                              ),
                            ),
                            child: controller.currentStep.value == 0
                                ? _buildStep1()
                                : controller.currentStep.value == 1
                                ? _buildStep2()
                                : _buildStep3(),
                          ),
                          const SizedBox(height: 40),

                          // WIZARD NAVIGATION BUTTONS
                          Row(
                            children: [
                              if (controller.currentStep.value > 0)
                                Expanded(
                                  flex: 2,
                                  child: DynamicButton(
                                    onTap: controller.previousStep,
                                    backgroundColor: Colors.transparent,
                                    strokeColor: Colors.grey.shade300,
                                    hoverColor: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    builder: (h) => const Center(
                                      child: Text(
                                        'BACK',
                                        style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ),
                              if (controller.currentStep.value > 0) const SizedBox(width: 16),
                              Expanded(
                                flex: 4,
                                child: Obx(() {
                                  bool disableNext = controller.currentStep.value == 0 && (controller.isDomainChecking.value || !controller.isDomainAvailable.value || controller.isInstitutionIdChecking.value || !controller.isInstitutionIdAvailable.value);
                                  bool isSubmit = controller.currentStep.value == 2;

                                  return DynamicButton(
                                    onTap: disableNext ? null : () => isSubmit ? controller.submitRegistration(context) : controller.nextStep(context),
                                    backgroundColor: disableNext ? Colors.grey.shade400 : _primarySoft,
                                    hoverColor: disableNext ? Colors.grey.shade400 : _primarySoft.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(8),
                                    isLoading: controller.isSubmitting.value,
                                    builder: (h) => Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          isSubmit ? 'SUBMIT REGISTRATION' : 'NEXT STEP',
                                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.0),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(isSubmit ? Remix.send_plane_fill : Remix.arrow_right_s_line, color: Colors.white, size: 16),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
