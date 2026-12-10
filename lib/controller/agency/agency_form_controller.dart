// agency_form_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/widget/widget.dart';

class AgencyFormController extends GetxController {
  final AgencyModel? agencyData;
  AgencyFormController({this.agencyData});

  final dbRefs = Get.find<FirestoreReferences>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController imageController = TextEditingController();
  final imageUrl = Rx<String>('');
  final fileImage = Rxn<XFile>();

  // === DEFAULT REGISTERED TRUE ===
  final registered = RxBool(true);

  final isLoading = RxBool(false);

  @override
  void onReady() {
    super.onReady();
    initData();
  }

  Future<void> initData() async {
    if (agencyData != null) {
      nameController.text = agencyData!.name ?? '';
      imageController.text = agencyData!.image ?? '';
      imageUrl.value = agencyData!.image ?? '';
      // Gunakan data asli jika ada, jika null maka otomatis true
      registered.value = agencyData!.registered ?? true;
    }
  }

  void clearData() {
    nameController.text = '';
    imageController.text = '';
    imageUrl.value = '';
    fileImage.value = null;
    registered.value = true; // Reset ke default true
  }

  void save({required BuildContext context}) async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate()) {
      if (context.mounted) NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      return;
    }
    isLoading.value = true;
    DocumentReference ref = dbRefs.agencyRef.doc(agencyData?.id);

    if (fileImage.value != null) {
      await uploadImage();
    } else if (imageController.text.isNotEmpty) {
      imageUrl.value = imageController.text;
    }

    final List<String> searchIndex = AppHelper.searchIndexGenerator(nameController.text).cast<String>();
    AgencyModel dataAgency = AgencyModel(
      id: ref.id,
      name: nameController.text,
      registered: registered.value,
      image: imageUrl.value.isNotEmpty ? imageUrl.value : null,
      searchIndex: searchIndex.isNotEmpty ? searchIndex : null,
      createdAt: agencyData?.createdAt,
    );

    if (agencyData == null) {
      await ref.set(dataAgency.toFirestore());
      if (context.mounted) NotificationWidget(title: tr('success'), description: tr('data_saved_successfully')).success(context);
      clearData();
    } else {
      await ref.set(dataAgency.toFirestore(), SetOptions(merge: true));
      if (context.mounted) AppNavigation.goBack(context: context);
    }
    isLoading.value = false;
  }

  Future<void> uploadImage() async {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    String extension = '.jpg';
    String uploadPath = 'agency/$fileName$extension';
    TaskSnapshot? uploadTasks = await StorageService.uploadFile(file: fileImage.value!, path: uploadPath, contentType: 'image/jpeg');
    if (uploadTasks != null) {
      imageUrl.value = await uploadTasks.ref.getDownloadURL();
    }
  }
}
