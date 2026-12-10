import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/widget.dart';

class SchoolUserFormController extends GetxController {
  final UserModel? userData;
  final SchoolModel school;
  SchoolUserFormController({this.userData, required this.school});
  final dbRefs = Get.find<FirestoreReferences>();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  GlobalKey<FormState> formUpdatePasswordKey = GlobalKey<FormState>();
  GlobalKey<FormState> formUpdateEmailKey = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController regIdController = TextEditingController();
  TextEditingController occupationController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController updatePasswordController = TextEditingController();
  TextEditingController updateEmailController = TextEditingController();

  final birthdate = Rxn<Timestamp>();
  final gender = Rxn<String>();
  final userType = Rxn<UserType>();
  final imageUrl = Rx<String>('');
  final fileImage = Rxn<XFile>();
  final isLoading = RxBool(false);
  final updateLoading = RxBool(false);
  final updateEmailLoading = RxBool(false);

  @override
  void onReady() {
    super.onReady();
    initData();
  }

  Future<void> initData() async {
    if (userData != null) {
      nameController.text = userData!.name ?? '';
      regIdController.text = userData!.regId ?? '';
      occupationController.text = userData!.occupation ?? '';
      descriptionController.text = userData!.description ?? '';
      addressController.text = userData!.address ?? '';
      phoneController.text = userData!.phone ?? '';
      emailController.text = userData!.email ?? '';
      imageUrl.value = userData!.image ?? '';
      userType.value = UserModel.userTypeEnum(userData!.role);
      birthdate.value = userData!.birthdate;
      gender.value = userData!.gender;
      addressController.text = userData!.address ?? '';
      updateEmailController.text = userData!.email ?? '';
    }
  }

  void clearData() {
    nameController.text = '';
    regIdController.text = '';
    occupationController.text = '';
    descriptionController.text = '';
    addressController.text = '';
    emailController.text = '';
    passwordController.text = '';
    phoneController.text = '';
    imageUrl.value = '';
    birthdate.value = null;
    gender.value = null;
    addressController.text = '';
    updatePasswordController.text = '';
    updateEmailController.text = '';
  }

  void addUser({required BuildContext context}) async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate() || userType.value == null) {
      if (context.mounted) NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      return;
    }

    String email0 = emailController.text.toLowerCase().trim();
    String password0 = passwordController.text;

    isLoading.value = true;

    try {
      var addUser = await addAuthUser({
        'email': email0,
        'password': password0,
        'name': nameController.text,
        'agencyId': school.agencyId,
        'schoolId': school.id,
        'role': UserModel.userTypeString(userType.value),
      });

      if (addUser.data['success'] != true) return;

      var uid = addUser.data['uid'];

      final userRef = dbRefs.userRef;
      DocumentReference ref = userRef.doc(uid);

      if (fileImage.value != null) {
        await uploadImage();
      }

      List<String>? searchIndex = {...AppHelper.searchIndexGenerator(nameController.text.trim()), email0}.toList();

      UserModel dataUser = UserModel(
        name: nameController.text,
        gender: gender.value,
        birthdate: birthdate.value,
        searchIndex: searchIndex,
        occupation: occupationController.text,
        description: descriptionController.text,
        role: userData != null ? null : UserModel.userTypeString(userType.value),
        email: email0,
        schoolId: school.id,
        agencyId: school.agencyId,
        image: imageUrl.value,
        phone: phoneController.text.trim(),
        regId: regIdController.text.trim(),
        address: addressController.text,
        status: UserStatus.active,
      );

      await ref.set(dataUser.toFirestore(), SetOptions(merge: true));

      if (context.mounted) NotificationWidget(title: tr('success'), description: tr('data_saved_successfully')).success(context);
      clearData();
    } catch (e) {
      if (context.mounted) SnackBarWidget.errorSnackbar(context: context, message: e.toString());
      print(e);
    }

    isLoading.value = false;
  }

  void editUser({required BuildContext context}) async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate() || userType.value == null) {
      if (context.mounted) NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      return;
    }

    final userRef = dbRefs.userRef;
    isLoading.value = true;
    DocumentReference ref = userRef.doc(userData?.id);

    try {
      if (fileImage.value != null) {
        await uploadImage();
      }

      UserModel dataUser = UserModel(
        name: nameController.text,
        gender: gender.value,
        birthdate: birthdate.value,
        searchIndex: AppHelper.searchIndexGenerator(nameController.text.trim()),
        occupation: occupationController.text,
        description: descriptionController.text,
        image: imageUrl.value,
        phone: phoneController.text.trim(),
        regId: regIdController.text.trim(),
        address: addressController.text,
      );

      await ref.set(dataUser.toFirestore(), SetOptions(merge: true));

      if (context.mounted) NotificationWidget(title: tr('success'), description: tr('data_updated_successfully')).success(context);
      Future.delayed(Duration(seconds: 3));
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) SnackBarWidget.errorSnackbar(context: context, message: e.toString());
      print(e);
    }
    isLoading.value = false;
  }

  void updatePassword({required BuildContext context}) async {
    if (updateLoading.value) return;
    if (userData == null) return;
    if (updatePasswordController.text.isEmpty) {
      if (context.mounted) NotificationWidget(title: tr('error'), description: tr('enter_new_password')).error(context);
      return;
    }
    if (!formUpdatePasswordKey.currentState!.validate()) {
      if (context.mounted) NotificationWidget(title: tr('error'), description: tr('password_validation_failed')).error(context);
      return;
    }

    updateLoading.value = true;

    try {
      var updatePasswordResult = await updateAuthUserPassword({
        'uid': userData!.id,
        'password': updatePasswordController.text,
      });
      if (updatePasswordResult.data != true) {
        throw Exception('Failed to update password');
      }

      if (context.mounted) {
        NotificationWidget(title: tr('success'), description: tr('password_updated_successfully')).success(context);
        updatePasswordController.clear();
      }
    } catch (e) {
      if (context.mounted) SnackBarWidget.errorSnackbar(context: context, message: e.toString());
      print(e);
    } finally {
      updateLoading.value = false;
    }
  }

  void updateEmail({required BuildContext context}) async {
    if (updateEmailLoading.value) return;
    if (userData == null) return;
    if (updateEmailController.text.isEmpty) {
      if (context.mounted) NotificationWidget(title: tr('error'), description: tr('enter_new_email')).error(context);
      return;
    }
    if (!formUpdateEmailKey.currentState!.validate()) {
      if (context.mounted) NotificationWidget(title: tr('error'), description: tr('email_validation_failed')).error(context);
      return;
    }

    updateEmailLoading.value = true;

    try {
      var updateEmailResult = await updateAuthUserEmail({
        'uid': userData!.id,
        'email': updateEmailController.text.toLowerCase().trim(),
      });
      if (updateEmailResult.data != true) {
        throw Exception('Failed to update email');
      }

      // Update Firestore with the new email
      final userRef = dbRefs.userRef.doc(userData!.id);
      await userRef.update({'email': updateEmailController.text.toLowerCase().trim()});

      if (context.mounted) {
        NotificationWidget(title: tr('success'), description: tr('email_updated_successfully')).success(context);
        emailController.text = updateEmailController.text; // Sync with main form display
      }
    } catch (e) {
      if (context.mounted) SnackBarWidget.errorSnackbar(context: context, message: e.toString());
      print(e);
    } finally {
      updateEmailLoading.value = false;
    }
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
