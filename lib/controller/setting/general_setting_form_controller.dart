import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/model/setting/setting_model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/widget.dart';

class GeneralSettingFormController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Text fields (need controllers for input)
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final footerController = TextEditingController();

  // SOCIAL URLS (text input)
  final whatsappUrlController = TextEditingController();
  final facebookUrlController = TextEditingController();
  final instagramUrlController = TextEditingController();
  final youtubeUrlController = TextEditingController();

  // IMAGE: Use RxString + Rxn<XFile>
  final logoUrl = ''.obs;
  final logoImage = Rxn<XFile>();

  GeneralSettingFormController() {
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      final dbRefs = Get.find<FirestoreReferences>();
      final snapshot = await dbRefs.settingRef.doc('general_setting').get();
      if (snapshot.exists) {
        final settings = SettingModel.fromFirestore(snapshot);
        nameController.text = settings.name ?? '';
        emailController.text = settings.email ?? '';
        phoneController.text = settings.phone ?? '';
        addressController.text = settings.address ?? '';
        descriptionController.text = settings.description ?? '';
        footerController.text = settings.footer ?? '';
        whatsappUrlController.text = settings.whatsappUrl ?? '';
        facebookUrlController.text = settings.facebookUrl ?? '';
        instagramUrlController.text = settings.instagramUrl ?? '';
        youtubeUrlController.text = settings.youtubeUrl ?? '';

        // Set RxString
        logoUrl.value = settings.logo ?? '';
      }
    } catch (e) {
      debugPrint('Error fetching settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save({required BuildContext context}) async {
    if (!formKey.currentState!.validate()) return;
    if (isSaving.value) return;

    isSaving.value = true;
    try {
      final dbRefs = Get.find<FirestoreReferences>();
      String? finalLogoUrl = logoUrl.value;

      // Upload new logo if selected
      if (logoImage.value != null) {
        finalLogoUrl = await _uploadImage(logoImage.value!, 'logo');
      }

      final settings = SettingModel(
        name: nameController.text,
        logo: finalLogoUrl,
        email: emailController.text,
        phone: phoneController.text,
        address: addressController.text,
        description: descriptionController.text,
        footer: footerController.text,
        whatsappUrl: whatsappUrlController.text,
        facebookUrl: facebookUrlController.text,
        instagramUrl: instagramUrlController.text,
        youtubeUrl: youtubeUrlController.text,
      );

      final ref = dbRefs.settingRef.doc('general_setting');
      final snapshot = await ref.get();
      if (snapshot.exists) {
        await ref.set(settings.toFirestore(exceptNull: true), SetOptions(merge: true));
      } else {
        await ref.set(settings.toFirestore(exceptNull: true));
      }

      SnackBarWidget.successSnackbar(context: context, message: tr('settings_saved'));
    } catch (e) {
      debugPrint('Error saving settings: $e');
      SnackBarWidget.errorSnackbar(context: context, message: tr('error_saving_settings'));
    } finally {
      isSaving.value = false;
    }
  }

  Future<String> _uploadImage(XFile image, String type) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$type.jpg';
    final path = 'general_settings/$fileName';
    final task = await StorageService.uploadFile(file: image, path: path, contentType: 'image/jpeg');
    final url = await task!.ref.getDownloadURL();
    return url;
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    whatsappUrlController.dispose();
    facebookUrlController.dispose();
    instagramUrlController.dispose();
    youtubeUrlController.dispose();
    super.onClose();
  }
}
