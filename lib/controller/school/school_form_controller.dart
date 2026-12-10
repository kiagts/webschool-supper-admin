// school_form_controller.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/widget/widget.dart';
import 'package:teraschool/routes/go_routes_config.dart';

class SchoolFormController extends GetxController {
  final SchoolModel? schoolData;
  SchoolFormController({this.schoolData});

  final dbRefs = Get.find<FirestoreReferences>();
  final formKey = GlobalKey<FormState>();

  final isLoading = true.obs;
  final isSaving = false.obs;

  // --- Domain Validation State ---
  final isDomainChecking = false.obs;
  final isDomainAvailable = false.obs;
  final domainValidationMessage = ''.obs;
  final hasDomainChanged = false.obs;

  // --- Institution ID Validation State ---
  final isInstitutionIdChecking = false.obs;
  final isInstitutionIdAvailable = false.obs;
  final institutionIdValidationMessage = ''.obs;
  final hasInstitutionIdChanged = false.obs;

  // Controllers
  final nameController = TextEditingController();
  final institutionCodeController = TextEditingController();
  final logoController = TextEditingController();
  final textLogoController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final domainController = TextEditingController();
  final addressController = TextEditingController();
  final descriptionController = TextEditingController();
  final gptApiKeyController = TextEditingController();
  final pexelApiKeyController = TextEditingController();

  final runningYears = <String>[].obs;
  final selectedRunningYear = Rxn<String>();
  final logoImage = Rxn<XFile>();
  final textLogoImage = Rxn<XFile>();
  final agencies = <AgencyModel>[].obs;
  final selectedAgencyId = Rxn<String>();

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    institutionCodeController.addListener(() {
      hasInstitutionIdChanged.value = true;
      validateInstitutionId(institutionCodeController.text.trim());
    });

    domainController.addListener(() {
      hasDomainChanged.value = true;
      validateDomain(domainController.text.trim());
    });
  }

  @override
  void onReady() async {
    super.onReady();
    _generateRunningYears();

    await Future.wait([
      _fetchAgencies(),
    ]);

    await fetchSchoolData();
  }

  void _generateRunningYears() {
    final currentYear = DateTime.now().year;
    for (int i = -4; i <= 4; i++) {
      final startYear = currentYear + i;
      final endYear = startYear + 1;
      runningYears.add('$startYear-$endYear');
    }
  }

  Future<void> _fetchAgencies() async {
    try {
      final snapshot = await dbRefs.agencyRef.get();
      agencies.value = snapshot.docs.map((doc) => AgencyModel.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Error fetching agencies: $e');
    }
  }

  Future<void> fetchSchoolData() async {
    try {
      if (schoolData != null) {
        nameController.text = schoolData!.name ?? '';
        institutionCodeController.text = schoolData!.institutionCode ?? '';
        logoController.text = schoolData!.logo ?? '';
        textLogoController.text = schoolData!.textLogo ?? '';
        emailController.text = schoolData!.email ?? '';
        phoneController.text = schoolData!.phone ?? '';
        addressController.text = schoolData!.address ?? '';
        descriptionController.text = schoolData!.description ?? '';
        selectedRunningYear.value = schoolData!.runningYear;
        gptApiKeyController.text = schoolData!.gptApiKey ?? '';
        pexelApiKeyController.text = schoolData!.pexelApiKey ?? '';
        selectedAgencyId.value = schoolData!.agencyId;
        domainController.text = schoolData!.domain ?? '';

        if (domainController.text.isNotEmpty) {
          isDomainAvailable.value = true;
          domainValidationMessage.value = '';
        }
        if (institutionCodeController.text.isNotEmpty) {
          isInstitutionIdAvailable.value = true;
          institutionIdValidationMessage.value = '';
        }
      } else {
        selectedRunningYear.value = SchoolModel.getDefaultRunningYear();
      }
    } catch (e) {
      debugPrint('Error fetching school data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void validateInstitutionId(String id) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (schoolData != null && !hasInstitutionIdChanged.value) return;

      if (id.isEmpty) {
        institutionIdValidationMessage.value = tr('required');
        isInstitutionIdAvailable.value = false;
        return;
      }

      final validPattern = RegExp(r'^[a-zA-Z0-9]+$');
      if (!validPattern.hasMatch(id)) {
        institutionIdValidationMessage.value = tr('only_alphanumeric_allowed');
        isInstitutionIdAvailable.value = false;
        return;
      }

      isInstitutionIdChecking.value = true;
      try {
        if (schoolData != null && schoolData!.institutionCode == id) {
          isInstitutionIdAvailable.value = true;
          institutionIdValidationMessage.value = '';
        } else {
          final snapshot = await dbRefs.schoolRef.where('institution_code', isEqualTo: id).get();
          if (snapshot.docs.isEmpty) {
            isInstitutionIdAvailable.value = true;
            institutionIdValidationMessage.value = 'Code is available';
          } else {
            isInstitutionIdAvailable.value = false;
            institutionIdValidationMessage.value = 'Code is already taken';
          }
        }
      } catch (e) {
        institutionIdValidationMessage.value = 'Error checking code';
        isInstitutionIdAvailable.value = false;
      } finally {
        isInstitutionIdChecking.value = false;
      }
    });
  }

  void validateDomain(String domainName) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (schoolData != null && !hasDomainChanged.value) return;

      if (domainName.isEmpty) {
        domainValidationMessage.value = tr('required');
        isDomainAvailable.value = false;
        return;
      }

      final validPattern = RegExp(r'^[a-zA-Z0-9._-]+$');
      if (!validPattern.hasMatch(domainName)) {
        domainValidationMessage.value = 'Only numbers, hyphens, underscores & alphabet';
        isDomainAvailable.value = false;
        return;
      }

      isDomainChecking.value = true;
      try {
        if (schoolData != null && schoolData!.domain == domainName) {
          domainValidationMessage.value = '';
          isDomainAvailable.value = true;
        } else {
          final snapshot = await dbRefs.schoolRef.where('domain', isEqualTo: domainName).get();
          if (snapshot.docs.isEmpty) {
            domainValidationMessage.value = 'Domain is available';
            isDomainAvailable.value = true;
          } else {
            domainValidationMessage.value = 'Domain already taken';
            isDomainAvailable.value = false;
          }
        }
      } catch (e) {
        domainValidationMessage.value = 'Error checking domain';
        isDomainAvailable.value = false;
      } finally {
        isDomainChecking.value = false;
      }
    });
  }

  Future<String> _uploadImage(XFile image, String type) async {
    String fileName = '${DateTime.now().millisecondsSinceEpoch}_$type.jpg';
    String uploadPath = 'school/$fileName';
    final task = await StorageService.uploadFile(file: image, path: uploadPath, contentType: 'image/jpeg');
    return task != null ? await task.ref.getDownloadURL() : '';
  }

  void save({required BuildContext context}) async {
    if (!formKey.currentState!.validate()) {
      NotificationWidget(title: 'Error', description: 'Please fill all required fields').error(context);
      return;
    }

    if (isDomainChecking.value || !isDomainAvailable.value) {
      NotificationWidget(title: 'Domain Error', description: domainValidationMessage.value.isNotEmpty ? domainValidationMessage.value : 'Please check domain field').error(context);
      return;
    }

    if (institutionCodeController.text.isNotEmpty && (isInstitutionIdChecking.value || !isInstitutionIdAvailable.value)) {
      NotificationWidget(title: 'Code Error', description: institutionIdValidationMessage.value.isNotEmpty ? institutionIdValidationMessage.value : 'Please check institution code').error(context);
      return;
    }

    if (isSaving.value) return;
    isSaving.value = true;

    try {
      String? logoUrl = logoController.text;
      String? textLogoUrl = textLogoController.text;

      if (logoImage.value != null) {
        logoUrl = await _uploadImage(logoImage.value!, 'logo');
      }
      if (textLogoImage.value != null) {
        textLogoUrl = await _uploadImage(textLogoImage.value!, 'text_logo');
      }

      final fullDomain = domainController.text.trim();
      DocumentReference ref = dbRefs.schoolRef.doc(schoolData?.id ?? dbRefs.schoolRef.doc().id);

      final school = SchoolModel(
        id: ref.id,
        institutionCode: institutionCodeController.text.isNotEmpty ? institutionCodeController.text : null,
        name: nameController.text,
        logo: logoUrl,
        textLogo: textLogoUrl,
        email: emailController.text.isNotEmpty ? emailController.text : null,
        phone: phoneController.text.isNotEmpty ? phoneController.text : null,
        address: addressController.text.isNotEmpty ? addressController.text : null,
        description: descriptionController.text.isNotEmpty ? descriptionController.text : null,
        runningYear: selectedRunningYear.value,
        gptApiKey: gptApiKeyController.text.isNotEmpty ? gptApiKeyController.text : null,
        pexelApiKey: pexelApiKeyController.text.isNotEmpty ? pexelApiKeyController.text : null,
        agencyId: selectedAgencyId.value,
        domain: fullDomain.isNotEmpty ? fullDomain : null,
        createdAt: schoolData?.createdAt,
        searchIndex: AppHelper.searchIndexGenerator(nameController.text.toLowerCase().trim()),
      );

      if (schoolData == null) {
        await ref.set(school.toFirestore(exceptNull: true));
        NotificationWidget(title: 'Success', description: 'School created successfully').success(context);
        AppNavigation.goBack(context: context);
      } else {
        await ref.set(school.toFirestore(exceptNull: true), SetOptions(merge: true));
        NotificationWidget(title: 'Success', description: 'School updated successfully').success(context);
        AppNavigation.goBack(context: context);
      }
    } catch (e) {
      debugPrint('Error saving school: $e');
      NotificationWidget(title: 'Error', description: 'Failed to save school').error(context);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    nameController.dispose();
    institutionCodeController.dispose();
    logoController.dispose();
    textLogoController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    gptApiKeyController.dispose();
    pexelApiKeyController.dispose();
    domainController.dispose();
    super.onClose();
  }
}
