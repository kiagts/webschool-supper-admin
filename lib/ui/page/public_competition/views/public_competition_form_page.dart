import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/service/service.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';

import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';

import '../controllers/public_competition_form_controller.dart';

class PublicCompetitionFormPage extends StatefulWidget {
  final PublicCompetitionModel? competition;
  const PublicCompetitionFormPage({super.key, this.competition});

  @override
  State<PublicCompetitionFormPage> createState() => _PublicCompetitionFormPageState();
}

class _PublicCompetitionFormPageState extends State<PublicCompetitionFormPage> {
  late PublicCompetitionFormController controller;

  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _accentGlow = const Color(0xFFE56A63).withValues(alpha: 0.15);
  final Color _successSoft = const Color(0xFF23C16B);

  @override
  void initState() {
    super.initState();
    controller = Get.put(PublicCompetitionFormController(competitionData: widget.competition));
  }

  @override
  void dispose() {
    Get.delete<PublicCompetitionFormController>();
    super.dispose();
  }

  Widget _buildFuturisticImageUploader() {
    return Center(
      child: Obx(() {
        final hasImage = controller.tempBannerImageUrl.value.isNotEmpty || controller.tempBannerImage.value != null;
        return InkWell(
          onTap: () => showModalBottom(
            context: context,
            child: ImagePickerSheet(
              cameraTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.camera, context: context);
                if (getImage != null) controller.tempBannerImage.value = getImage;
              },
              galleryTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.gallery, context: context);
                if (getImage != null) controller.tempBannerImage.value = getImage;
              },
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: hasImage ? Colors.transparent : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: hasImage ? _primarySoft.withValues(alpha: 0.5) : Colors.grey.shade200, width: 2),
              boxShadow: hasImage ? [BoxShadow(color: _accentGlow, blurRadius: 20, offset: const Offset(0, 8))] : [],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: controller.tempBannerImage.value != null
                        ? (kIsWeb ? Image.network(controller.tempBannerImage.value!.path, fit: BoxFit.cover, width: double.infinity) : Image.file(File(controller.tempBannerImage.value!.path), fit: BoxFit.cover, width: double.infinity))
                        : Image.network(controller.tempBannerImageUrl.value, fit: BoxFit.cover, width: double.infinity),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Remix.image_add_line, color: _primarySoft, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload Event Banner',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        );
      }),
    );
  }

  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: maxLines == 1 ? 45 : null,
          child: TextFormField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: AppDecoration.inputTextStyle(context),
            validator: MultiValidator([RequiredValidator(errorText: 'Required')]).call,
            decoration: AppDecoration.customInputDecoration(
              context,
              hintText: 'Enter $title...',
              borderRadius: 8,
              bgColor: const Color(0xFFF9FAFB),
            ).copyWith(isDense: true),
          ),
        ),
      ],
    );
  }

  // 🔹 WIDGET PICKER TANGGAL DIPERBARUI 🔹
  Widget _datePickerField(String title, String type, Rx<DateTime?> dateObservable) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        Obx(() {
          final dateObj = dateObservable.value;
          final dateStr = dateObj != null ? DateFormat('dd MMM yyyy').format(dateObj) : 'Select Date';
          return InkWell(
            onTap: () => controller.pickDate(context, type: type),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Remix.calendar_2_line, size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 10),
                  Text(dateStr, style: TextStyle(fontSize: 13, color: dateObj != null ? Colors.black87 : Colors.grey.shade400)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAdminSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'EVENT ADMINS (PANITIA)',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller.searchAdminController,
          onChanged: controller.onSearchAdminChanged,
          style: AppDecoration.inputTextStyle(context),
          decoration: AppDecoration.customInputDecoration(
            context,
            hintText: 'Search user by name or email...',
            prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
            borderRadius: 8,
            bgColor: const Color(0xFFF9FAFB),
          ).copyWith(isDense: true),
        ),
        const SizedBox(height: 8),

        Obx(() {
          if (controller.isSearchingUsers.value) {
            return const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (controller.searchResultUsers.isEmpty && controller.searchAdminController.text.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text('No users found', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            );
          }
          if (controller.searchResultUsers.isNotEmpty) {
            return Container(
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: controller.searchResultUsers.length,
                separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (context, index) {
                  final u = controller.searchResultUsers[index];
                  final isAdded = controller.selectedAdmins.any((a) => a.id == u.id);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), shape: BoxShape.circle),
                      child: ClipOval(
                        child: (u.image != null && u.image!.isNotEmpty) ? Image.network(u.image!, fit: BoxFit.cover) : Icon(Remix.user_3_fill, size: 18, color: _primarySoft),
                      ),
                    ),
                    title: Text(u.name ?? 'Unknown', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    subtitle: Text(u.email ?? (u.role ?? 'User'), style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    trailing: isAdded
                        ? Icon(Remix.check_line, color: _successSoft)
                        : IconButton(
                            icon: Icon(Remix.add_line, color: _primarySoft),
                            onPressed: () => controller.addAdmin(u),
                          ),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        }),

        Obx(() {
          if (controller.selectedAdmins.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text('Selected Admins (${controller.selectedAdmins.length})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: controller.selectedAdmins.map((admin) {
                  return Container(
                    padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: ClipOval(
                            child: (admin.image != null && admin.image!.isNotEmpty) ? Image.network(admin.image!, fit: BoxFit.cover) : Icon(Remix.user_3_fill, size: 12, color: _primarySoft),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          admin.name ?? 'Unknown',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => controller.removeAdmin(admin),
                          child: Icon(Remix.close_circle_fill, size: 16, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        }),
      ],
    );
  }

  void _showSchoolSelectionDialog() {
    controller.searchSchoolQuery.value = '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Select Allowed Schools', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
            child: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    onChanged: (val) => controller.searchSchoolQuery.value = val,
                    style: AppDecoration.inputTextStyle(context),
                    decoration: AppDecoration.customInputDecoration(
                      context,
                      hintText: 'Search school name...',
                      prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
                      borderRadius: 8,
                      bgColor: const Color(0xFFF9FAFB),
                    ).copyWith(isDense: true),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Obx(() {
                      if (controller.isSchoolsLoading.value) {
                        return Center(child: CircularProgressIndicator(color: _primarySoft));
                      }

                      final filteredSchools = controller.filteredAvailableSchools;

                      if (filteredSchools.isEmpty) {
                        return Center(
                          child: Text('No schools found.', style: TextStyle(color: Colors.grey.shade500)),
                        );
                      }

                      return ListView.builder(
                        itemCount: filteredSchools.length,
                        itemBuilder: (context, index) {
                          final school = filteredSchools[index];

                          return Obx(
                            () {
                              final isSelected = controller.selectedSchools.any((s) => s.id == school.id);
                              return CheckboxListTile(
                                activeColor: _primarySoft,
                                title: Text(school.name ?? 'Unknown', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                                subtitle: Text(school.institutionCode ?? '-', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                value: isSelected,
                                onChanged: (val) {
                                  controller.toggleSchool(school);
                                },
                              );
                            },
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Done',
                style: TextStyle(color: _primarySoft, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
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
          widget.competition == null ? 'CREATE EVENT' : 'EDIT EVENT',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Form(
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
                padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 30 : 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10))],
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Remix.sword_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Competition Configuration',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text('Setup stages and survival rules.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    _buildFuturisticImageUploader(),
                    const SizedBox(height: 24),

                    _futuristicInputField('Event Title', controller.titleController),
                    const SizedBox(height: 16),
                    _futuristicInputField('Description', controller.descriptionController, maxLines: 4),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _futuristicInputField('Organizer Name', controller.organizerController)),
                        const SizedBox(width: 16),
                        Expanded(child: _futuristicInputField('Max Participants', controller.maxParticipantsController, type: TextInputType.number)),
                      ],
                    ),

                    // 🔹 FORM RENTANG WAKTU PENDAFTARAN & PELAKSANAAN 🔹
                    const SizedBox(height: 24),
                    const Text(
                      'REGISTRATION PERIOD',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _datePickerField('Registration Start', 'reg_start', controller.registrationStartDate)),
                        const SizedBox(width: 16),
                        Expanded(child: _datePickerField('Registration End', 'reg_end', controller.registrationEndDate)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'EVENT SCHEDULE',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _datePickerField('Event Start Date', 'event_start', controller.startDate)),
                        const SizedBox(width: 16),
                        Expanded(child: _datePickerField('Event End Date', 'event_end', controller.endDate)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    _buildAdminSelectionSection(),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 32),

                    const Text(
                      'TARGET AUDIENCE',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: controller.availableAudiences.map((audience) {
                          final isChecked = controller.selectedAudiences.contains(audience);
                          return InkWell(
                            onTap: () => controller.toggleAudience(audience),
                            borderRadius: BorderRadius.circular(30),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isChecked ? _primarySoft : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: isChecked ? _primarySoft : Colors.grey.shade200, width: 1.5),
                                boxShadow: isChecked ? [BoxShadow(color: _primarySoft.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))] : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(isChecked ? Remix.check_line : Remix.add_line, color: isChecked ? Colors.white : Colors.grey.shade500, size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    audience.toUpperCase(),
                                    style: TextStyle(fontSize: 11, fontWeight: isChecked ? FontWeight.w600 : FontWeight.w500, color: isChecked ? Colors.white : Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 32),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Remix.building_line, color: _primarySoft, size: 18),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Restrict to Specific Schools?',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                  ),
                                ],
                              ),
                              Obx(
                                () => CupertinoSwitch(
                                  activeTrackColor: _primarySoft,
                                  value: controller.isRestrictedToSchools.value,
                                  onChanged: (v) {
                                    controller.isRestrictedToSchools.value = v;
                                    if (!v) controller.selectedSchools.clear();
                                  },
                                ),
                              ),
                            ],
                          ),

                          Obx(() {
                            if (!controller.isRestrictedToSchools.value) return const SizedBox.shrink();
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16),
                                InkWell(
                                  onTap: _showSchoolSelectionDialog,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.white,
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          controller.selectedSchools.isEmpty ? 'Select allowed schools...' : '${controller.selectedSchools.length} Schools Selected',
                                          style: TextStyle(fontSize: 13, color: controller.selectedSchools.isEmpty ? Colors.grey.shade500 : Colors.black87, fontWeight: FontWeight.w500),
                                        ),
                                        Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500),
                                      ],
                                    ),
                                  ),
                                ),
                                if (controller.selectedSchools.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: controller.selectedSchools.map((school) {
                                      return Chip(
                                        label: Text(school.name ?? 'Unknown', style: const TextStyle(fontSize: 11, color: Colors.black87)),
                                        backgroundColor: Colors.white,
                                        side: BorderSide(color: Colors.grey.shade200),
                                        deleteIconColor: Colors.grey.shade400,
                                        onDeleted: () => controller.toggleSchool(school),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ],
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 32),

                    const Text(
                      'REGISTRATION ACCESSIBILITY',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() {
                            final isPublic = controller.accessibility.value == 'public';
                            return InkWell(
                              onTap: () => controller.accessibility.value = 'public',
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isPublic ? _primarySoft.withValues(alpha: 0.1) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isPublic ? _primarySoft : Colors.grey.shade300, width: 2),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Remix.earth_line, color: isPublic ? _primarySoft : Colors.grey, size: 24),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Public Access',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isPublic ? _primarySoft : Colors.black87),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('Terbuka umum. Semua user yang memenuhi kriteria dapat mendaftar.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.4)),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Obx(() {
                            final isPrivate = controller.accessibility.value == 'private';
                            return InkWell(
                              onTap: () => controller.accessibility.value = 'private',
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isPrivate ? _primarySoft.withValues(alpha: 0.1) : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isPrivate ? _primarySoft : Colors.grey.shade300, width: 2),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Remix.lock_password_line, color: isPrivate ? _primarySoft : Colors.grey, size: 24),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Private (Voucher)',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: isPrivate ? _primarySoft : Colors.black87),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('Dapat dilihat, tapi pendaftaran hanya melalui Kode Voucher/Admin.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.4)),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 32),

                    Row(
                      children: [
                        Expanded(child: _futuristicInputField('Registration Fee (IDR)', controller.feeController, type: TextInputType.number)),
                        const SizedBox(width: 16),
                        Expanded(child: _futuristicInputField('Total Prize Pool (IDR)', controller.prizePoolController, type: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFAFA),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.grey.shade100),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Remix.coupon_line, color: Color(0xFF23C16B), size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'Free Reg',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                Obx(
                                  () => CupertinoSwitch(
                                    activeTrackColor: const Color(0xFF23C16B),
                                    value: controller.isFree.value,
                                    onChanged: (v) => controller.isFree.value = v,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                                    Icon(Remix.vip_crown_line, color: Colors.amber.shade600, size: 16),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Premium',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
                                    ),
                                  ],
                                ),
                                Obx(
                                  () => CupertinoSwitch(
                                    activeTrackColor: Colors.amber.shade600,
                                    value: controller.isPremium.value,
                                    onChanged: (v) => controller.isPremium.value = v,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: Obx(
                        () => DynamicButton(
                          onTap: controller.isLoading.value ? null : () => controller.save(context: context),
                          backgroundColor: _primarySoft,
                          hoverColor: _primarySoft.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                          isLoading: controller.isLoading.value,
                          builder: (isHovered) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.competition == null ? 'PUBLISH EVENT' : 'UPDATE EVENT',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Remix.arrow_right_up_line, color: Colors.white, size: 16),
                              ],
                            );
                          },
                        ),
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
