import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/app_snackbar.dart';

import 'setting_controller.dart';

class ContactPageSettingController extends GetxController {
  final isLoading = true.obs;
  final isSaving = false.obs;
  final headerImageController = TextEditingController();
  final headerImage = Rxn<XFile>();
  final dbRefs = Get.find<FirestoreReferences>();
  final SettingController settingController = Get.find<SettingController>();

  ContactPageSettingController() {
    fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      final settings = settingController.contactPageSettings.value;
      if (settings != null) {
        headerImageController.text = settings['header_image'] ?? '';
      }
    } catch (e) {
      debugPrint('Error fetching contact page settings: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save({required BuildContext context}) async {
    if (isSaving.value) return;

    isSaving.value = true;
    try {
      String? headerImageUrl = headerImageController.text;
      if (headerImage.value != null) {
        headerImageUrl = await _uploadImage(headerImage.value!, 'header_image');
      }

      final updatedSettings = {
        'header_image': headerImageUrl,
      };

      await dbRefs.frontendSettingsRef.doc('contact_page').set(updatedSettings, SetOptions(merge: true));
      AppSnackbar.success(context, AppHelper.translate('settings_saved'));
    } catch (e) {
      debugPrint('Error saving contact page settings: $e');
      AppSnackbar.error(context, AppHelper.translate('error_saving_settings'));
    } finally {
      isSaving.value = false;
    }
  }

  Future<String> _uploadImage(XFile image, String type) async {
    String fileName = '${DateTime.now().millisecondsSinceEpoch}_$type.jpg';
    String uploadPath = 'contact_page_settings/$fileName';
    final task = await StorageService.uploadFile(file: image, path: uploadPath, contentType: 'image/jpeg');
    return task != null ? await task.ref.getDownloadURL() : '';
  }
}
