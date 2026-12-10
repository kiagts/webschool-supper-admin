import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../../model/marketplace/ebook/public_ebook_category_model.dart';
import '../../../../model/marketplace/ebook/public_ebook_model.dart';
import '../../../../widget/notification_widget.dart';
import '../controllers/public_ebook_form_controller.dart';

class PublicEbookFormPage extends StatefulWidget {
  final PublicEbookModel? ebook;

  const PublicEbookFormPage({super.key, this.ebook});

  @override
  State<PublicEbookFormPage> createState() => _PublicEbookFormPageState();
}

class _PublicEbookFormPageState extends State<PublicEbookFormPage> {
  late final PublicEbookFormController formCtrl;

  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _bgScaffold = const Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    formCtrl = Get.put(PublicEbookFormController(editingEbook: widget.ebook));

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
    Get.delete<PublicEbookFormController>();
    super.dispose();
  }

  // ==========================================
  // DIALOG MANAGER KATEGORI (Dynamic Category)
  // ==========================================
  void _showCategoryManagerDialog() {
    final TextEditingController newCatCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Manage Categories",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              IconButton(icon: const Icon(Remix.close_line, size: 20), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => Navigator.pop(context)),
            ],
          ),
          content: SizedBox(
            width: 400,
            height: 400,
            child: Column(
              children: [
                Expanded(
                  child: Obx(() {
                    if (formCtrl.ebookCategories.isEmpty) {
                      return Center(
                        child: Text("No categories yet.", style: TextStyle(color: Colors.grey.shade400)),
                      );
                    }
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: formCtrl.ebookCategories.length,
                      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
                      itemBuilder: (context, index) {
                        final cat = formCtrl.ebookCategories[index];
                        final isSelected = formCtrl.selectedCategoryObj.value?.id == cat.id;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                          tileColor: isSelected ? _primarySoft.withOpacity(0.05) : Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          title: Text(
                            cat.name,
                            style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal, color: isSelected ? _primarySoft : Colors.black87),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Remix.edit_line, size: 16, color: Colors.blue.shade300),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  newCatCtrl.text = cat.name;
                                  _showEditCategoryDialog(cat);
                                },
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(Remix.delete_bin_line, size: 16, color: Colors.red.shade300),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  NotificationWidget(title: 'Delete Category', description: 'Are you sure?').deleteAlert(
                                    context: context,
                                    onConfirm: () async => await formCtrl.deleteCategory(cat.id, context),
                                  );
                                },
                              ),
                            ],
                          ),
                          onTap: () {
                            formCtrl.selectedCategoryObj.value = cat;
                            Navigator.pop(context);
                          },
                        );
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newCatCtrl,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: "New category name...",
                            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (newCatCtrl.text.isNotEmpty) {
                            formCtrl.addCategory(newCatCtrl.text, context);
                            newCatCtrl.clear();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: _primarySoft, borderRadius: BorderRadius.circular(6)),
                          child: const Icon(Remix.add_line, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditCategoryDialog(PublicEbookCategoryModel cat) {
    final TextEditingController editCtrl = TextEditingController(text: cat.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Edit Category", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        content: TextField(
          controller: editCtrl,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              formCtrl.editCategory(cat.id, editCtrl.text, context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _primarySoft, foregroundColor: Colors.white),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Category",
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _showCategoryManagerDialog,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(
                  () => Text(
                    formCtrl.selectedCategoryObj.value?.name ?? "Select or manage category",
                    style: TextStyle(fontSize: 13, color: formCtrl.selectedCategoryObj.value != null ? Colors.black87 : Colors.grey.shade400),
                  ),
                ),
                Icon(Remix.list_settings_line, color: Colors.grey.shade500, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================
  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.ebook != null;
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
          isEditing ? "Edit Ebook Metadata" : "New Ebook",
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
                          _buildSectionTitle("Book Cover"),
                          const SizedBox(height: 16),
                          _buildImagePicker(),
                          const SizedBox(height: 32),

                          _buildSectionTitle("Basic Information"),
                          const SizedBox(height: 16),

                          _buildSoftTextField(controller: formCtrl.titleCtrl, label: "Ebook Title", hint: "e.g., The Art of Flutter", icon: Remix.text_spacing, validator: (v) => v!.isEmpty ? "Required" : null),
                          const SizedBox(height: 16),
                          _buildSoftTextField(controller: formCtrl.descCtrl, label: "Description / Synopsis", hint: "What is this book about?", icon: Remix.file_text_line, maxLines: 4, validator: (v) => v!.isEmpty ? "Required" : null),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildSoftTextField(controller: formCtrl.authorCtrl, label: "Author", hint: "e.g., John Doe", icon: Remix.user_5_line, validator: (v) => v!.isEmpty ? "Required" : null),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSoftTextField(controller: formCtrl.publisherCtrl, label: "Publisher", hint: "e.g., Tera Press", icon: Remix.building_4_line),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildDropdown(label: "Language", items: ['id', 'en'], rxValue: formCtrl.selectedLanguage),
                              ),
                              const SizedBox(width: 16),
                              Expanded(child: _buildDynamicCategorySelector()),
                            ],
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Publishing Metadata"),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: _buildSoftTextField(controller: formCtrl.isbnCtrl, label: "ISBN (Optional)", hint: "e.g., 978-3-16-148410-0", icon: Remix.barcode_line),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSoftTextField(controller: formCtrl.editionCtrl, label: "Edition", hint: "e.g., 2nd Edition", icon: Remix.bookmark_line),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildSoftTextField(controller: formCtrl.totalPagesCtrl, label: "Total Pages", hint: "e.g., 350", icon: Remix.pages_line, keyboardType: TextInputType.number),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Ebook Files & Format"),
                          const SizedBox(height: 16),

                          _buildDropdown(label: "Available Format", items: ['pdf', 'epub', 'both'], rxValue: formCtrl.selectedFormat),
                          const SizedBox(height: 16),

                          Obx(() {
                            final format = formCtrl.selectedFormat.value;
                            return AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              alignment: Alignment.topCenter,
                              curve: Curves.easeInOut,
                              child: Column(
                                children: [
                                  if (format == 'pdf' || format == 'both') ...[
                                    _buildFileUploadRow(
                                      label: "PDF File URL",
                                      controller: formCtrl.pdfUrlCtrl,
                                      loadingState: formCtrl.upLoadingPdf,
                                      progressState: formCtrl.uploadPdfProgress,
                                      onUploadTap: () => formCtrl.uploadEbookAsset(context, allowedExtensions: ['pdf'], targetUrlCtrl: formCtrl.pdfUrlCtrl, loadingIndicator: formCtrl.upLoadingPdf, progressIndicator: formCtrl.uploadPdfProgress, isMainFile: true),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (format == 'epub' || format == 'both') ...[
                                    _buildFileUploadRow(
                                      label: "EPUB File URL",
                                      controller: formCtrl.epubUrlCtrl,
                                      loadingState: formCtrl.upLoadingEpub,
                                      progressState: formCtrl.uploadEpubProgress,
                                      onUploadTap: () => formCtrl.uploadEbookAsset(context, allowedExtensions: ['epub'], targetUrlCtrl: formCtrl.epubUrlCtrl, loadingIndicator: formCtrl.upLoadingEpub, progressIndicator: formCtrl.uploadEpubProgress, isMainFile: true),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  _buildFileUploadRow(
                                    label: "Preview File URL (Optional)",
                                    controller: formCtrl.previewUrlCtrl,
                                    loadingState: formCtrl.upLoadingPreview,
                                    progressState: formCtrl.uploadPreviewProgress,
                                    onUploadTap: () => formCtrl.uploadEbookAsset(context, allowedExtensions: ['pdf', 'epub'], targetUrlCtrl: formCtrl.previewUrlCtrl, loadingIndicator: formCtrl.upLoadingPreview, progressIndicator: formCtrl.uploadPreviewProgress, isMainFile: false),
                                  ),
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Pricing & Access"),
                          const SizedBox(height: 16),

                          Obx(
                            () => Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text("Set as Free Ebook", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                activeColor: _primarySoft,
                                value: formCtrl.isFree.value,
                                onChanged: (val) {
                                  formCtrl.isFree.value = val ?? false;
                                  if (val == true) formCtrl.priceCtrl.clear();
                                },
                              ),
                            ),
                          ),

                          // 🔹 TAMBAHAN: Centang Akses Premium
                          Obx(
                            () => Material(
                              color: Colors.transparent,
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text("Premium Access", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  "Dapat diakses langsung oleh pelanggan Premium (baik berbayar atau free)",
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                ),
                                activeColor: _primarySoft,
                                value: formCtrl.isPremium.value,
                                onChanged: (val) {
                                  formCtrl.isPremium.value = val ?? false;
                                },
                              ),
                            ),
                          ),

                          Obx(
                            () => AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              alignment: Alignment.topCenter,
                              curve: Curves.easeInOut,
                              child: formCtrl.isFree.value
                                  ? const SizedBox(width: double.infinity)
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: _buildSoftTextField(controller: formCtrl.priceCtrl, label: "Price (Rp)", hint: "0", icon: Remix.price_tag_3_line, keyboardType: TextInputType.number, validator: (v) => v!.isEmpty && !formCtrl.isFree.value ? "Required" : null),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 32),
                          _buildSectionTitle("Configuration"),
                          const SizedBox(height: 16),
                          _buildPublishToggle(),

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

  // --- UI HELPERS BAWAHAN ---
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: formCtrl.pickCoverImage,
        child: Obx(() {
          final XFile? file = formCtrl.selectedCoverFile.value;
          final String? url = formCtrl.existingCoverUrl;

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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Icon(Remix.book_3_line, color: _primarySoft, size: 32),
                ),
                const SizedBox(height: 12),
                Text("Tap to upload Cover", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            );
          }

          return SizedBox(
            width: 200,
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: imageContent,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFileUploadRow({required String label, required TextEditingController controller, required RxBool loadingState, required RxDouble progressState, required VoidCallback onUploadTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Enter direct URL or upload file...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  prefixIcon: Icon(Remix.link_m, color: Colors.grey.shade400, size: 18),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => InkWell(
                onTap: loadingState.value ? null : onUploadTap,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Center(
                    child: loadingState.value ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: _primarySoft, strokeWidth: 2)) : Icon(Remix.upload_cloud_2_line, color: _primarySoft, size: 20),
                  ),
                ),
              ),
            ),
          ],
        ),
        Obx(() {
          return AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: (loadingState.value && progressState.value > 0)
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(value: progressState.value / 100, color: _primarySoft, backgroundColor: _primarySoft.withOpacity(0.2)),
                  )
                : const SizedBox(width: double.infinity),
          );
        }),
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
                        child: Text(e.toUpperCase(), style: const TextStyle(fontSize: 13)),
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
                  "Publish Ebook",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                Text("Make this Ebook visible to users", style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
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
                        formCtrl.saveEbook().then((success) {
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
                child: formCtrl.isLoading.value ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : Text(isEditing ? "Save Changes" : "Create Ebook", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
