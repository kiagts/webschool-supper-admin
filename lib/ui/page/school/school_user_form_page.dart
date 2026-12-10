import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_user_form_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/service/service.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/widget.dart';

class SchoolUserFormPage extends StatefulWidget {
  final UserModel? user;
  final SchoolModel school;
  const SchoolUserFormPage({super.key, this.user, required this.school});

  @override
  State<SchoolUserFormPage> createState() => _SchoolUserFormPageState();
}

class _SchoolUserFormPageState extends State<SchoolUserFormPage> {
  late SchoolUserFormController userFormController;

  // === CLEAN FUTURISTIC PASTEL PALETTE ===
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _warningSoft = const Color(0xFFF6A000);

  @override
  void initState() {
    super.initState();
    userFormController = Get.put(SchoolUserFormController(userData: widget.user, school: widget.school));
  }

  @override
  void dispose() {
    super.dispose();
    Get.delete<SchoolUserFormController>();
  }

  // === WIDGET: FUTURISTIC INPUT FIELD ===
  Widget _futuristicInputField({
    required String title,
    required TextEditingController ctrl,
    IconData? prefixIcon,
    TextInputType? type,
    bool obscureText = false,
    bool enable = true,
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
          keyboardType: type,
          obscureText: obscureText,
          enabled: enable,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          validator: validator,
          decoration: InputDecoration(
            hintText: 'Enter ${title.replaceAll('*', '')}...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.grey.shade400, size: 18) : null,
            filled: true,
            fillColor: enable ? const Color(0xFFF9FAFB) : Colors.grey.shade200,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _primarySoft.withValues(alpha: 0.5), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.redAccent),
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
        final hasImage = userFormController.imageUrl.value.isNotEmpty || userFormController.fileImage.value != null;
        return InkWell(
          onTap: () => showModalBottom(
            context: context,
            child: ImagePickerSheet(
              cameraTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.camera, context: context);
                if (getImage != null) userFormController.fileImage.value = getImage;
              },
              galleryTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.gallery, context: context);
                if (getImage != null) userFormController.fileImage.value = getImage;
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
                    child: userFormController.fileImage.value != null ? Image.file(File(userFormController.fileImage.value!.path), fit: BoxFit.cover) : Image.network(userFormController.imageUrl.value, fit: BoxFit.cover),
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
                        'Upload Photo',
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
          widget.user == null ? 'CREATE USER' : 'EDIT USER',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Obx(
        () => Align(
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
                          child: Icon(Remix.user_settings_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppHelper.translate('user_form').toTitleCase(),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              const Text('Configure personal data and credentials.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // === MAIN FORM ===
                    Form(
                      key: userFormController.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFuturisticImageUploader(),
                          const SizedBox(height: 24),

                          // User Type Segment
                          _userType(),
                          const SizedBox(height: 24),

                          StaggeredGrid.count(
                            crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            children: [
                              StaggeredGridTile.fit(
                                crossAxisCellCount: 1,
                                child: _futuristicInputField(
                                  title: '${tr('name').toTitleCase()}*',
                                  ctrl: userFormController.nameController,
                                  prefixIcon: Remix.user_line,
                                  validator: MultiValidator([RequiredValidator(errorText: 'required')]).call,
                                ),
                              ),
                              if (widget.user == null)
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(
                                    title: '${tr('email').toTitleCase()}*',
                                    ctrl: userFormController.emailController,
                                    enable: widget.user == null,
                                    prefixIcon: Remix.mail_line,
                                    validator: MultiValidator([
                                      RequiredValidator(errorText: 'required'),
                                      EmailValidator(errorText: tr('enter_valid_email_address').toSentenceCase()),
                                    ]).call,
                                  ),
                                ),
                              if (widget.user == null)
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: ValueListenableBuilder(
                                    valueListenable: userFormController.passwordController,
                                    builder: (context, value, child) {
                                      return _futuristicInputField(
                                        title: '${tr('password').toTitleCase()}*',
                                        ctrl: userFormController.passwordController,
                                        obscureText: true,
                                        prefixIcon: Remix.key_2_line,
                                        validator: MultiValidator([
                                          RequiredValidator(errorText: 'required'),
                                          MinLengthValidator(8, errorText: tr('password_validation_digit', args: ['8']).toSentenceCase()),
                                        ]).call,
                                      );
                                    },
                                  ),
                                ),
                              StaggeredGridTile.fit(
                                crossAxisCellCount: 1,
                                child: _futuristicInputField(
                                  title: tr('phone').toTitleCase(),
                                  ctrl: userFormController.phoneController,
                                  prefixIcon: Remix.phone_line,
                                ),
                              ),
                              StaggeredGridTile.fit(
                                crossAxisCellCount: 1,
                                child: _futuristicInputField(
                                  title: tr('address').toTitleCase(),
                                  ctrl: userFormController.addressController,
                                  prefixIcon: Remix.map_pin_2_line,
                                ),
                              ),
                              StaggeredGridTile.fit(crossAxisCellCount: 1, child: _birthdateField()),
                              StaggeredGridTile.fit(crossAxisCellCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1, child: _gender()),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '* ${tr('is_required')}',
                      style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 24),

                    // === SAVE BUTTON ===
                    SolidButtonWidget(
                      height: 45,
                      onTap: widget.user == null ? () => userFormController.addUser(context: context) : () => userFormController.editUser(context: context),
                      isLoading: userFormController.isLoading.value,
                      bgColor: _primarySoft,
                      child: Text(
                        tr('save').toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                      ),
                    ),

                    // === UPDATE SECTION (IF EDIT) ===
                    if (widget.user != null) ...[
                      const SizedBox(height: 30),
                      Divider(color: Colors.grey.shade200, thickness: 1.5),
                      const SizedBox(height: 20),

                      // Update Password
                      Form(
                        key: userFormController.formUpdatePasswordKey,
                        child: ValueListenableBuilder(
                          valueListenable: userFormController.updatePasswordController,
                          builder: (context, value, child) {
                            return _futuristicInputField(
                              title: tr('update_password').toTitleCase(),
                              ctrl: userFormController.updatePasswordController,
                              obscureText: true,
                              prefixIcon: Remix.lock_password_line,
                              validator: MultiValidator([
                                MinLengthValidator(8, errorText: tr('password_validation_digit', args: ['8']).toSentenceCase()),
                              ]).call,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SolidButtonWidget(
                        height: 45,
                        onTap: () => userFormController.updatePassword(context: context),
                        isLoading: userFormController.updateLoading.value,
                        bgColor: _warningSoft,
                        child: Text(
                          tr('update_password').toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Update Email
                      Form(
                        key: userFormController.formUpdateEmailKey,
                        child: ValueListenableBuilder(
                          valueListenable: userFormController.updateEmailController,
                          builder: (context, value, child) {
                            return _futuristicInputField(
                              title: tr('update_email').toTitleCase(),
                              ctrl: userFormController.updateEmailController,
                              prefixIcon: Remix.mail_send_line,
                              validator: MultiValidator([
                                EmailValidator(errorText: tr('enter_valid_email_address').toSentenceCase()),
                              ]).call,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      SolidButtonWidget(
                        height: 45,
                        onTap: () => userFormController.updateEmail(context: context),
                        isLoading: userFormController.updateEmailLoading.value,
                        bgColor: _successSoft,
                        child: Text(
                          tr('update_email').toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- COMPONENT: USER TYPE ---
  Widget _userType() {
    UserType? type = userFormController.userType.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Role Type',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: UserType.values.map((val) {
              bool selected = type == val;
              return GestureDetector(
                onTap: widget.user != null ? null : () => userFormController.userType.value = val,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? _primarySoft : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: selected ? _primarySoft : Colors.grey.shade200),
                    boxShadow: selected ? [BoxShadow(color: _accentGlow, blurRadius: 10, offset: const Offset(0, 4))] : [],
                  ),
                  child: Text(
                    tr('${UserModel.userTypeString(val)}').toSentenceCase(),
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // --- COMPONENT: GENDER ---
  Widget _gender() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('gender').toTitleCase(),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            _softRadioTile('male', tr('male').toTitleCase()),
            const SizedBox(width: 16),
            _softRadioTile('female', tr('female').toTitleCase()),
          ],
        ),
      ],
    );
  }

  Widget _softRadioTile(String value, String label) {
    bool isSelected = userFormController.gender.value == value;
    return GestureDetector(
      onTap: () => userFormController.gender.value = value,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _primarySoft.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? _primarySoft : Colors.transparent),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Remix.radio_button_line : Remix.checkbox_blank_circle_line,
              color: isSelected ? _primarySoft : Colors.grey.shade400,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(fontSize: 13, color: isSelected ? _primarySoft : Colors.black87, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // --- COMPONENT: BIRTHDATE ---
  Widget _birthdateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('birthdate').toTitleCase(),
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () async {
            var showDate = await showDatePicker(
              context: context,
              initialDate: userFormController.birthdate.value?.toDate() ?? DateTime.now(),
              firstDate: DateTime(1800),
              lastDate: DateTime.now(),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ColorScheme.light(primary: _primarySoft, onPrimary: Colors.white, onSurface: Colors.black87),
                  ),
                  child: child!,
                );
              },
            );
            if (showDate != null) userFormController.birthdate.value = Timestamp.fromDate(showDate);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Remix.calendar_line, color: Colors.grey.shade400, size: 18),
                const SizedBox(width: 15),
                if (userFormController.birthdate.value == null) ...[
                  Text(tr('select_birthdate').toSentenceCase(), style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                ] else ...[
                  Text(
                    AppHelper.dateFormat(timestamp: userFormController.birthdate.value, format: 'dd/MM/yyyy'),
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
