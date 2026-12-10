import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../../model/marketplace/course/public_course_model.dart';
import '../controllers/public_course_form_controller.dart';

class PublicCourseFormPage extends StatefulWidget {
  final PublicCourseModel? course;

  const PublicCourseFormPage({super.key, this.course});

  @override
  State<PublicCourseFormPage> createState() => _PublicCourseFormPageState();
}

class _PublicCourseFormPageState extends State<PublicCourseFormPage> {
  late final PublicCourseFormController formCtrl;

  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _bgScaffold = const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    formCtrl = Get.put(PublicCourseFormController(editingCourse: widget.course));

    ever(formCtrl.successMessage, (String msg) {
      if (msg.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: _primarySoft));
        formCtrl.successMessage.value = '';
      }
    });

    ever(formCtrl.errorMessage, (String msg) {
      if (msg.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
        formCtrl.errorMessage.value = '';
      }
    });
  }

  @override
  void dispose() {
    Get.delete<PublicCourseFormController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.course != null;
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: _bgScaffold,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_line, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? "Edit Course Metadata" : "New Course",
          style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Container(
            margin: EdgeInsets.only(top: isDesktop ? 16.0 : 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: isDesktop ? const BorderRadius.vertical(top: Radius.circular(24)) : BorderRadius.zero,
              border: isDesktop ? Border.all(color: Colors.grey.shade200, width: 1) : null,
            ),
            child: ClipRRect(
              borderRadius: isDesktop ? const BorderRadius.vertical(top: Radius.circular(24)) : BorderRadius.zero,
              child: Column(
                children: [
                  Expanded(
                    child: Form(
                      key: formCtrl.formKey,
                      child: ListView(
                        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 24),
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildSectionTitle("Basic Information"),
                          const SizedBox(height: 16),
                          _buildImagePicker(),
                          const SizedBox(height: 24),

                          _buildSoftTextField(controller: formCtrl.titleCtrl, label: "Course Title", hint: "e.g., Flutter Masterclass", icon: Remix.text_spacing, validator: (v) => v!.isEmpty ? "Required" : null),
                          const SizedBox(height: 16),
                          _buildSoftTextField(controller: formCtrl.descCtrl, label: "Description", hint: "Describe what they will learn...", icon: Remix.file_text_line, maxLines: 4, validator: (v) => v!.isEmpty ? "Required" : null),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildDropdown(label: "Level", items: ['Beginner', 'Intermediate', 'Advanced'], rxValue: formCtrl.selectedLevel),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildDropdown(label: "Category", items: ['Technology', 'Business', 'Design', 'Science'], rxValue: formCtrl.selectedCategory),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildSoftTextField(controller: formCtrl.instructorCtrl, label: "Instructor Name", hint: "John Doe", icon: Remix.user_line, validator: (v) => v!.isEmpty ? "Required" : null),
                          const SizedBox(height: 16),
                          _buildSoftTextField(controller: formCtrl.estimatedDurationCtrl, label: "Estimated Duration", hint: "e.g., 4 Weeks, 12 Hours", icon: Remix.time_line),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Pricing"),
                          const SizedBox(height: 16),

                          Obx(
                            () => CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text("Set as Free Course", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              activeColor: _primarySoft,
                              value: formCtrl.isFree.value,
                              onChanged: (val) {
                                formCtrl.isFree.value = val ?? false;
                                if (val == true) formCtrl.priceCtrl.clear();
                              },
                            ),
                          ),

                          Obx(
                            () => formCtrl.isFree.value
                                ? const SizedBox.shrink()
                                : _buildSoftTextField(controller: formCtrl.priceCtrl, label: "Price (Rp)", hint: "0", icon: Remix.price_tag_3_line, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty && !formCtrl.isFree.value ? "Required" : null),
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Configuration"),
                          const SizedBox(height: 16),
                          _buildPublishToggle(),

                          if (isEditing) ...[
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(12)),
                              child: const Row(
                                children: [
                                  Icon(Remix.information_line, color: Color(0xFF5B8DEF)),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text("Curriculum (Sections & Lessons) managed in the Curriculum Builder.", style: TextStyle(fontSize: 12, color: Color(0xFF5B8DEF))),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                  _buildBottomNav(isEditing, isDesktop),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Thumbnail Image",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: formCtrl.pickThumbnail,
          child: Obx(() {
            final XFile? file = formCtrl.selectedImageFile.value;
            final String? url = formCtrl.existingThumbnailUrl;

            Widget imageContent;
            if (file != null) {
              imageContent = kIsWeb ? Image.network(file.path, fit: BoxFit.cover, width: double.infinity) : Image.file(File(file.path), fit: BoxFit.cover, width: double.infinity);
            } else if (url != null && url.isNotEmpty) {
              imageContent = Image.network(url, fit: BoxFit.cover, width: double.infinity);
            } else {
              imageContent = Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Icon(Remix.image_line, color: _primarySoft, size: 24),
                  ),
                  const SizedBox(height: 10),
                  Text("Tap to upload thumbnail", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              );
            }

            return Container(
              height: 160,
              width: double.infinity,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: imageContent,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDropdown({required String label, required List<String> items, required RxString rxValue}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: rxValue.value,
                isExpanded: true,
                icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500),
                items: items
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e, style: const TextStyle(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) rxValue.value = v;
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPublishToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: Icon(Remix.eye_line, color: _primarySoft, size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Publish Course",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                Text("Make this course visible to users", style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Obx(() => Switch(value: formCtrl.isPublished.value, activeThumbColor: _primarySoft, onChanged: (v) => formCtrl.isPublished.value = v)),
        ],
      ),
    );
  }

  Widget _buildSoftTextField({required TextEditingController controller, required String label, required String hint, required IconData icon, int maxLines = 1, TextInputType keyboardType = TextInputType.text, String? Function(String?)? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: maxLines == 1 ? Icon(icon, color: Colors.grey.shade400, size: 18) : null,
            filled: true,
            fillColor: Colors.grey.shade50,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav(bool isEditing, bool isDesktop) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 40 : 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: isDesktop ? Alignment.centerRight : Alignment.center,
          child: SizedBox(
            width: isDesktop ? null : double.infinity,
            child: Obx(
              () => ElevatedButton(
                onPressed: formCtrl.isLoading.value
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        formCtrl.saveCourse().then((success) {
                          if (success && mounted) Navigator.pop(context);
                        });
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primarySoft,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: 14, horizontal: isDesktop ? 32 : 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: formCtrl.isLoading.value ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(isEditing ? "Save Changes" : "Create Course", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
