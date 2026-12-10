// package_form_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/package/package_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/widget.dart';

class PackageFormController extends GetxController {
  final PackageModel? packageData;
  PackageFormController({this.packageData});

  final dbRefs = Get.find<FirestoreReferences>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Controllers Baru
  TextEditingController nameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController durationDaysController = TextEditingController();
  TextEditingController priceController = TextEditingController();
  TextEditingController discountPriceController = TextEditingController();

  final RxBool isPopular = false.obs;

  // Fitur Premium Siswa
  final List<String> availableFeatures = ['AD_FREE_EXPERIENCE', 'UNLIMITED_QUIZZES', 'PREMIUM_VIDEO_LESSONS', 'OFFLINE_DOWNLOADS', 'LIVE_MENTORING', 'AI_TUTOR_ASSISTANCE', 'PRIORITY_SUPPORT', 'MOCK_EXAM_ACCESS'];

  final RxList<String> selectedFeatures = RxList<String>([]);
  final isLoading = RxBool(false);

  @override
  void onReady() {
    super.onReady();
    initData();
  }

  Future<void> initData() async {
    if (packageData != null) {
      nameController.text = packageData!.name;
      descriptionController.text = packageData!.description;
      durationDaysController.text = packageData!.durationDays.toString();
      priceController.text = packageData!.price.toString();
      discountPriceController.text = packageData!.discountPrice.toString();
      isPopular.value = packageData!.isPopular;

      if (packageData!.features.isNotEmpty) {
        selectedFeatures.value = packageData!.features.where((f) => f.enable).map((f) => f.name).toList();
      }
    }
  }

  void clearData() {
    nameController.clear();
    descriptionController.clear();
    durationDaysController.text = '0';
    priceController.text = '0.0';
    discountPriceController.text = '0.0';
    isPopular.value = false;
    selectedFeatures.clear();
  }

  void save({required BuildContext context}) async {
    if (isLoading.value) return;
    if (!formKey.currentState!.validate()) {
      if (context.mounted) {
        NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      }
      return;
    }
    isLoading.value = true;
    DocumentReference ref = dbRefs.packageRef.doc(packageData?.id);

    // Map fitur yang dipilih
    final List<Feature> features = availableFeatures
        .map(
          (module) => Feature(
            name: module,
            enable: selectedFeatures.contains(module),
          ),
        )
        .toList();

    PackageModel newPackage = PackageModel(
      id: ref.id,
      name: nameController.text,
      description: descriptionController.text,
      durationDays: int.tryParse(durationDaysController.text) ?? 0,
      price: double.tryParse(priceController.text) ?? 0.0,
      discountPrice: double.tryParse(discountPriceController.text) ?? 0.0,
      isPopular: isPopular.value,
      features: features,
    );

    if (packageData == null) {
      await ref.set(newPackage.toFirestore());
      if (context.mounted) {
        NotificationWidget(title: tr('success'), description: tr('data_saved_successfully')).success(context);
      }
      clearData();
    } else {
      await ref.set(newPackage.toFirestore(), SetOptions(merge: true));
      if (context.mounted) {
        AppNavigation.goBack(context: context);
      }
    }
    isLoading.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    durationDaysController.dispose();
    priceController.dispose();
    discountPriceController.dispose();
    super.onClose();
  }
}
