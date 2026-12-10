import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/widget.dart';

class UserAccountController extends GetxController {
  SettingController setting = Get.find();
  UserModel? userData = Get.find<UserController>().userData.value;
  final dbRefs = Get.find<FirestoreReferences>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  final birthdate = Rxn<Timestamp>();
  final gender = Rxn<String>();
  final imageUrl = Rx<String>('');
  final fileImage = Rxn<XFile>();
  final isLoading = RxBool(false);

  @override
  void onReady() {
    super.onReady();
    initData();
  }

  Future<void> initData() async {
    if (userData != null) {
      nameController.text = userData!.name ?? '';
      descriptionController.text = userData!.description ?? '';
      addressController.text = userData!.address ?? '';
      phoneController.text = userData!.phone ?? '';
      imageUrl.value = userData!.image ?? '';
      birthdate.value = userData!.birthdate;
      emailController.text = userData!.email ?? '';
      gender.value = userData!.gender;
      addressController.text = userData!.address ?? '';
    }
  }

  void clearData() {
    nameController.text = '';
    descriptionController.text = '';
    addressController.text = '';
    phoneController.text = '';
    imageUrl.value = '';
    birthdate.value = null;
    gender.value = null;
    addressController.text = '';
  }

  void save({required BuildContext context}) async {
    if (isLoading.value || userData == null) return;
    if (!formKey.currentState!.validate()) {
      if (context.mounted) NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      return;
    }
    isLoading.value = true;
    DocumentReference ref = dbRefs.userRef.doc(userData?.id);

    if (fileImage.value != null) {
      await uploadImage();
    }

    List<String>? searchIndex = {...AppHelper.searchIndexGenerator(nameController.text.trim()), userData!.email ?? ''}.toList();

    UserModel dataUser = userData!.copyWith(name: nameController.text, gender: gender.value, birthdate: birthdate.value, searchIndex: searchIndex, description: descriptionController.text, image: imageUrl.value, phone: phoneController.text.trim(), address: addressController.text);

    await ref.set(dataUser.toFirestore(), SetOptions(merge: true));

    isLoading.value = false;
  }

  Future<void> uploadImage() async {
    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    String extension = '.jpg';
    String uploadPath = 'user/$fileName$extension';
    TaskSnapshot? uploadTasks = await StorageService.uploadFile(file: fileImage.value!, path: uploadPath, contentType: 'image/jpeg');
    if (uploadTasks != null) {
      imageUrl.value = await uploadTasks.ref.getDownloadURL();
    }
  }
}
