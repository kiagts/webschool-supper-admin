import 'dart:async';
import 'dart:typed_data'; // <-- TAMBAHAN UNTUK Uint8List
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/model/school/school_registration_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/widget.dart';

class SchoolRegistrationController extends GetxController {
  final dbRefs = Get.find<FirestoreReferences>();
  final formKey = GlobalKey<FormState>();

  // === TABS & WIZARD STATE ===
  final isStatusTab = false.obs;
  final currentStep = 0.obs;

  final isLoading = false.obs;
  final isSubmitting = false.obs;

  // === DATA SEKOLAH (Step 1) ===
  final schoolNameController = TextEditingController();
  final institutionCodeController = TextEditingController(); // NPSN
  final domainController = TextEditingController();
  final addressController = TextEditingController();

  final logoImage = Rxn<XFile>();
  final supportingDocumentFile = Rxn<PlatformFile>();

  // === KONTAK PENDAFTAR (Step 2) ===
  final contactPersonNameController = TextEditingController();
  final contactEmailController = TextEditingController();
  final contactPhoneController = TextEditingController();
  final whatsappNumberController = TextEditingController();
  final applicantMessageController = TextEditingController();

  // === AKUN ADMIN (Step 3) ===
  final adminEmailController = TextEditingController();
  final adminPasswordController = TextEditingController();
  final isPasswordVisible = false.obs;

  // === VALIDASI REAL-TIME ===
  final isDomainChecking = false.obs;
  final isDomainAvailable = false.obs;
  final domainValidationMessage = ''.obs;

  final isInstitutionIdChecking = false.obs;
  final isInstitutionIdAvailable = false.obs;
  final institutionIdValidationMessage = ''.obs;

  // === CHECK STATUS TAB ===
  final checkNpsnController = TextEditingController();
  final checkDomainController = TextEditingController();
  final checkStatusLoading = false.obs;
  final checkStatusResult = Rxn<SchoolRegistrationModel>();
  final checkStatusError = ''.obs;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    institutionCodeController.addListener(() {
      _validateInstitutionCode(institutionCodeController.text.trim());
    });
    domainController.addListener(() {
      _validateDomain(domainController.text.trim());
    });
  }

  // === FILE PICKER WIDGET LOGIC ===
  Future<void> pickSupportingDocument() async {
    try {
      // PERBAIKAN 1: Panggil pickFile secara langsung
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png', 'zip'],
      );

      if (file != null) {
        supportingDocumentFile.value = file;
      }
    } catch (e) {
      debugPrint('Error picking file: $e');
    }
  }

  // === WIZARD NAVIGATION ===
  void nextStep(BuildContext context) {
    if (currentStep.value == 0) {
      if (schoolNameController.text.isEmpty || institutionCodeController.text.isEmpty || domainController.text.isEmpty) {
        NotificationWidget(title: 'Incomplete', description: 'Please fill all required school info.').error(context);
        return;
      }
      if (!isDomainAvailable.value || !isInstitutionIdAvailable.value) {
        NotificationWidget(title: 'Error', description: 'Ensure NPSN and Domain are available.').error(context);
        return;
      }
    } else if (currentStep.value == 1) {
      if (contactPersonNameController.text.isEmpty || contactEmailController.text.isEmpty || contactPhoneController.text.isEmpty) {
        NotificationWidget(title: 'Incomplete', description: 'Please fill all required contact details.').error(context);
        return;
      }
    }

    if (currentStep.value < 2) {
      currentStep.value++;
    }
  }

  void previousStep() {
    if (currentStep.value > 0) {
      currentStep.value--;
    }
  }

  // === VALIDATIONS ===
  void _validateInstitutionCode(String code) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (code.isEmpty) {
        institutionIdValidationMessage.value = 'NPSN is required';
        isInstitutionIdAvailable.value = false;
        return;
      }
      isInstitutionIdChecking.value = true;
      try {
        final snapshot = await dbRefs.schoolRef.where('institution_code', isEqualTo: code).get();
        if (snapshot.docs.isEmpty) {
          isInstitutionIdAvailable.value = true;
          institutionIdValidationMessage.value = 'NPSN is available';
        } else {
          isInstitutionIdAvailable.value = false;
          institutionIdValidationMessage.value = 'NPSN already registered';
        }
      } catch (e) {
        institutionIdValidationMessage.value = 'Error checking NPSN';
        isInstitutionIdAvailable.value = false;
      } finally {
        isInstitutionIdChecking.value = false;
      }
    });
  }

  void _validateDomain(String domain) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (domain.isEmpty) {
        domainValidationMessage.value = 'Subdomain is required';
        isDomainAvailable.value = false;
        return;
      }
      final validPattern = RegExp(r'^[a-zA-Z0-9]+$');
      if (!validPattern.hasMatch(domain)) {
        domainValidationMessage.value = 'Only letters and numbers';
        isDomainAvailable.value = false;
        return;
      }
      isDomainChecking.value = true;
      try {
        final fullDomain = '${domain.toLowerCase()}.eduos.id';
        final snapshot = await dbRefs.schoolRef.where('domain', isEqualTo: fullDomain).get();
        if (snapshot.docs.isEmpty) {
          isDomainAvailable.value = true;
          domainValidationMessage.value = 'Subdomain available';
        } else {
          isDomainAvailable.value = false;
          domainValidationMessage.value = 'Subdomain already taken';
        }
      } catch (e) {
        domainValidationMessage.value = 'Error checking domain';
        isDomainAvailable.value = false;
      } finally {
        isDomainChecking.value = false;
      }
    });
  }

  Future<String?> _uploadFile(XFile file, String prefix) async {
    String ext = file.name.split('.').last.toLowerCase();
    String contentType = 'application/octet-stream';
    if (ext == 'pdf') {
      contentType = 'application/pdf';
    } else if (ext == 'png')
      contentType = 'image/png';
    else if (ext == 'jpg' || ext == 'jpeg')
      contentType = 'image/jpeg';
    else if (ext == 'doc' || ext == 'docx')
      contentType = 'application/msword';

    String fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    String uploadPath = 'school_registrations/$fileName';
    final task = await StorageService.uploadFile(file: file, path: uploadPath, contentType: contentType);
    return task != null ? await task.ref.getDownloadURL() : null;
  }

  // === SUBMIT REGISTRATION ===
  void submitRegistration(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;
    if (!isDomainAvailable.value || !isInstitutionIdAvailable.value) return;

    if (isSubmitting.value) return;
    isSubmitting.value = true;

    try {
      String? logoUrl;
      String? docUrl;

      if (logoImage.value != null) {
        logoUrl = await _uploadFile(logoImage.value!, 'logo');
      }

      // PERBAIKAN 2: Penanganan ekstraksi byte PlatformFile ke XFile
      if (supportingDocumentFile.value != null) {
        final pFile = supportingDocumentFile.value!;
        XFile docXFile;

        // Baca data secara asynchronous (kompatibel dengan file_picker v12)
        final Uint8List bytes = await pFile.readAsBytes();

        if (bytes.isNotEmpty) {
          // XFile.fromData aman digunakan untuk Web dan Desktop/Mobile
          docXFile = XFile.fromData(bytes, name: pFile.name);
        } else {
          // Fallback jika tidak ada bytes yang terbaca (hanya untuk mobile/desktop)
          docXFile = XFile(pFile.path!);
        }

        docUrl = await _uploadFile(docXFile, 'doc');
      }

      final currentYear = DateTime.now().year;
      final defaultRunningYear = DateTime.now().month >= 7 ? '$currentYear-${currentYear + 1}' : '${currentYear - 1}-$currentYear';
      final regDocRef = dbRefs.schoolRegistrationRef.doc();

      final registrationData = SchoolRegistrationModel(
        id: regDocRef.id,
        schoolName: schoolNameController.text.trim(),
        institutionCode: institutionCodeController.text.trim(),
        domain: '${domainController.text.trim().toLowerCase()}.eduos.id',
        type: 'school',
        address: addressController.text.trim(),
        logo: logoUrl,
        supportingDocument: docUrl,
        contactPersonName: contactPersonNameController.text.trim(),
        contactEmail: contactEmailController.text.trim(),
        contactPhone: contactPhoneController.text.trim(),
        whatsappNumber: whatsappNumberController.text.trim().isNotEmpty ? whatsappNumberController.text.trim() : contactPhoneController.text.trim(),
        applicantMessage: applicantMessageController.text.trim(),
        adminEmail: adminEmailController.text.trim(),
        adminPassword: adminPasswordController.text,
        runningYear: defaultRunningYear,
        status: 'pending',
      );

      await regDocRef.set(registrationData.toFirestore());

      NotificationWidget(title: 'Success', description: 'Registration submitted successfully.').success(context);

      // Reset Form & pindah ke tab Cek Status
      currentStep.value = 0;
      isStatusTab.value = true;
      checkNpsnController.text = institutionCodeController.text.trim();
      checkDomainController.text = domainController.text.trim().toLowerCase();
    } catch (e) {
      debugPrint('Error: $e');
      NotificationWidget(title: 'Failed', description: 'An error occurred.').error(context);
    } finally {
      isSubmitting.value = false;
    }
  }

  // === CHECK STATUS ===
  void checkRegistrationStatus() async {
    final npsn = checkNpsnController.text.trim();
    final domain = checkDomainController.text.trim().toLowerCase();

    if (npsn.isEmpty || domain.isEmpty) {
      checkStatusError.value = 'Please provide both NPSN and Subdomain.';
      return;
    }

    checkStatusLoading.value = true;
    checkStatusError.value = '';
    checkStatusResult.value = null;

    try {
      final fullDomain = '$domain.eduos.id';
      final snapshot = await dbRefs.schoolRegistrationRef.where('institution_code', isEqualTo: npsn).where('domain', isEqualTo: fullDomain).limit(1).get();

      if (snapshot.docs.isNotEmpty) {
        checkStatusResult.value = SchoolRegistrationModel.fromFirestore(snapshot.docs.first);
      } else {
        checkStatusError.value = 'Registration not found. Please check your NPSN and Domain combinations.';
      }
    } catch (e) {
      checkStatusError.value = 'Error checking status. Try again later.';
    } finally {
      checkStatusLoading.value = false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    schoolNameController.dispose();
    institutionCodeController.dispose();
    domainController.dispose();
    addressController.dispose();
    contactPersonNameController.dispose();
    contactEmailController.dispose();
    contactPhoneController.dispose();
    whatsappNumberController.dispose();
    applicantMessageController.dispose();
    adminEmailController.dispose();
    adminPasswordController.dispose();
    checkNpsnController.dispose();
    checkDomainController.dispose();
    super.onClose();
  }
}
