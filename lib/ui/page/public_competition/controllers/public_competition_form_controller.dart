import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/service/firebase_service.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/widget.dart';

class PublicCompetitionFormController extends GetxController {
  final PublicCompetitionModel? competitionData;
  PublicCompetitionFormController({this.competitionData});

  final dbRefs = Get.find<FirestoreReferences>();
  GlobalKey<FormState> formKey = GlobalKey<FormState>();

  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController organizerController = TextEditingController();
  TextEditingController maxParticipantsController = TextEditingController();
  TextEditingController feeController = TextEditingController();
  TextEditingController prizePoolController = TextEditingController();

  final RxBool isFree = false.obs;
  final RxBool isPremium = false.obs;

  final RxString accessibility = 'public'.obs; // 🔹 STATE ACCESSIBILITY

  final Rx<CompetitionStatus> status = CompetitionStatus.draft.obs;

  final List<String> availableAudiences = ['student', 'teacher', 'staff', 'parent'];
  final RxList<String> selectedAudiences = <String>[].obs;

  // --- FILTER INSTITUSI ---
  final RxBool isRestrictedToSchools = false.obs;
  final RxList<SchoolModel> availableSchools = <SchoolModel>[].obs;
  final RxList<SchoolModel> selectedSchools = <SchoolModel>[].obs;

  final RxString searchSchoolQuery = ''.obs;

  // --- ADMIN / PANITIA SELECTION ---
  final RxList<UserModel> selectedAdmins = <UserModel>[].obs;
  final RxList<UserModel> searchResultUsers = <UserModel>[].obs;
  final RxBool isSearchingUsers = false.obs;
  final TextEditingController searchAdminController = TextEditingController();
  Timer? _debounceTimer;

  // 🔹 WAKTU PENDAFTARAN & PELAKSANAAN 🔹
  final Rx<DateTime?> registrationStartDate = Rx<DateTime?>(null);
  final Rx<DateTime?> registrationEndDate = Rx<DateTime?>(null);
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);

  final isLoading = RxBool(false);
  final isSchoolsLoading = RxBool(false);

  final Rxn<XFile> tempBannerImage = Rxn<XFile>();
  final RxString tempBannerImageUrl = ''.obs;

  List<SchoolModel> get filteredAvailableSchools {
    if (searchSchoolQuery.value.isEmpty) {
      return availableSchools;
    }
    final query = searchSchoolQuery.value.toLowerCase();
    return availableSchools.where((s) => (s.name ?? '').toLowerCase().contains(query) || (s.institutionCode ?? '').toLowerCase().contains(query)).toList();
  }

  @override
  void onReady() {
    super.onReady();
    initData();
    loadSchools();
  }

  void initData() {
    if (competitionData != null) {
      titleController.text = competitionData!.title ?? '';
      descriptionController.text = competitionData!.description ?? '';
      organizerController.text = competitionData!.organizer ?? '';
      maxParticipantsController.text = (competitionData!.maxParticipants ?? 0).toString();
      feeController.text = (competitionData!.fee ?? 0.0).toString();
      prizePoolController.text = (competitionData!.prizePool ?? 0.0).toString();

      isFree.value = competitionData!.isFree ?? false;
      isPremium.value = competitionData!.isPremium ?? false;

      accessibility.value = competitionData!.accessibility ?? 'public'; // 🔹 LOAD ACCESSIBILITY

      status.value = competitionData!.status ?? CompetitionStatus.draft;

      isRestrictedToSchools.value = competitionData!.isRestrictedToSchools ?? false;
      tempBannerImageUrl.value = competitionData!.bannerImage ?? '';

      if (competitionData!.targetAudience != null) {
        selectedAudiences.assignAll(competitionData!.targetAudience!);
      }

      // 🔹 LOAD TANGGAL PENDAFTARAN & PELAKSANAAN 🔹
      if (competitionData!.registrationStartDate != null) registrationStartDate.value = competitionData!.registrationStartDate!.toDate();
      if (competitionData!.registrationEndDate != null) registrationEndDate.value = competitionData!.registrationEndDate!.toDate();
      if (competitionData!.startDate != null) startDate.value = competitionData!.startDate!.toDate();
      if (competitionData!.endDate != null) endDate.value = competitionData!.endDate!.toDate();

      if (competitionData!.adminIds != null && competitionData!.adminIds!.isNotEmpty) {
        _loadExistingAdmins(competitionData!.adminIds!);
      }
    }
  }

  Future<void> _loadExistingAdmins(List<String> adminIds) async {
    try {
      final fetched = await FirebaseService.getItemsByListId<UserModel>(
        collectionRef: dbRefs.userRef,
        listIds: adminIds,
        fromFirestore: (doc) => UserModel.fromFirestore(doc),
      );
      selectedAdmins.assignAll(fetched);
    } catch (e) {
      debugPrint('Failed to load existing admins: $e');
    }
  }

  Future<void> loadSchools() async {
    isSchoolsLoading.value = true;
    try {
      final snap = await dbRefs.schoolRef.orderBy('name').get();
      final List<SchoolModel> loadedSchools = snap.docs.map((doc) => SchoolModel.fromFirestore(doc)).toList();
      availableSchools.assignAll(loadedSchools);

      if (competitionData != null && competitionData!.allowedSchoolIds != null && competitionData!.allowedSchoolIds!.isNotEmpty) {
        final List<SchoolModel> previouslySelected = loadedSchools.where((s) => s.id != null && competitionData!.allowedSchoolIds!.contains(s.id)).toList();
        selectedSchools.assignAll(previouslySelected);
      }
    } catch (e) {
      debugPrint('Failed to load schools: $e');
    } finally {
      isSchoolsLoading.value = false;
    }
  }

  // --- FUNGSI ADMIN / PANITIA ---
  void onSearchAdminChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      searchAdmins(query);
    });
  }

  Future<void> searchAdmins(String query) async {
    if (query.trim().isEmpty) {
      searchResultUsers.clear();
      return;
    }
    isSearchingUsers.value = true;
    try {
      final snap = await dbRefs.userRef.where('search_index', arrayContains: query.trim().toLowerCase()).limit(10).get();
      final users = snap.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      searchResultUsers.assignAll(users);
    } catch (e) {
      debugPrint('Error searching admins: $e');
    } finally {
      isSearchingUsers.value = false;
    }
  }

  void addAdmin(UserModel user) {
    if (!selectedAdmins.any((u) => u.id == user.id)) {
      selectedAdmins.add(user);
    }
    searchAdminController.clear();
    searchResultUsers.clear();
  }

  void removeAdmin(UserModel user) {
    selectedAdmins.removeWhere((u) => u.id == user.id);
  }

  void toggleAudience(String audience) {
    if (selectedAudiences.contains(audience)) {
      selectedAudiences.remove(audience);
    } else {
      selectedAudiences.add(audience);
    }
  }

  void toggleSchool(SchoolModel school) {
    if (selectedSchools.any((s) => s.id == school.id)) {
      selectedSchools.removeWhere((s) => s.id == school.id);
    } else {
      selectedSchools.add(school);
    }
  }

  // 🔹 FUNGSI PICK DATE DIPERBARUI 🔹
  Future<void> pickDate(BuildContext context, {required String type}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      if (type == 'reg_start') registrationStartDate.value = picked;
      if (type == 'reg_end') registrationEndDate.value = picked;
      if (type == 'event_start') startDate.value = picked;
      if (type == 'event_end') endDate.value = picked;
    }
  }

  Future<String?> _uploadImage(XFile image) async {
    String fileName = '${DateTime.now().millisecondsSinceEpoch}_event_banner.jpg';
    String uploadPath = 'competitions/banners/$fileName';
    final task = await StorageService.uploadFile(file: image, path: uploadPath, contentType: 'image/jpeg');
    return task != null ? await task.ref.getDownloadURL() : null;
  }

  void save({required BuildContext context}) async {
    if (isLoading.value) return;

    if (!formKey.currentState!.validate()) {
      if (context.mounted) {
        NotificationWidget(title: tr('required_field'), description: tr('fill_required_field')).error(context);
      }
      return;
    }

    // 🔹 VALIDASI TANGGAL PENDAFTARAN & EVENT 🔹
    if (registrationStartDate.value == null || registrationEndDate.value == null || startDate.value == null || endDate.value == null) {
      if (context.mounted) {
        NotificationWidget(title: 'Date Required', description: 'Pastikan semua tanggal (pendaftaran & event) terisi.').error(context);
      }
      return;
    }

    // Pastikan tanggal event tidak mendahului tanggal pendaftaran
    if (startDate.value!.isBefore(registrationStartDate.value!)) {
      if (context.mounted) {
        NotificationWidget(title: 'Date Invalid', description: 'Tanggal Event tidak boleh mendahului Tanggal Pendaftaran.').error(context);
      }
      return;
    }

    if (selectedAudiences.isEmpty) {
      if (context.mounted) {
        NotificationWidget(title: 'Target Audience Required', description: 'Please select at least one target audience.').error(context);
      }
      return;
    }

    isLoading.value = true;

    try {
      DocumentReference ref = dbRefs.competitionRef.doc(competitionData?.id);
      final List<String> schoolIds = isRestrictedToSchools.value ? selectedSchools.map((s) => s.id!).toList() : [];
      final List<String> adminIds = selectedAdmins.map((u) => u.id!).toList();

      String? finalBannerUrl = competitionData?.bannerImage;
      if (tempBannerImage.value != null) {
        finalBannerUrl = await _uploadImage(tempBannerImage.value!);
      }

      PublicCompetitionModel newData = PublicCompetitionModel(
        id: ref.id,
        title: titleController.text,
        description: descriptionController.text,
        bannerImage: finalBannerUrl,
        organizer: organizerController.text,
        maxParticipants: int.tryParse(maxParticipantsController.text) ?? 0,
        fee: double.tryParse(feeController.text) ?? 0.0,
        prizePool: double.tryParse(prizePoolController.text) ?? 0.0,
        isFree: isFree.value,
        isPremium: isPremium.value,
        targetAudience: selectedAudiences.toList(),
        isRestrictedToSchools: isRestrictedToSchools.value,
        allowedSchoolIds: schoolIds,
        adminIds: adminIds,
        accessibility: accessibility.value, // 🔹 SIMPAN ACCESSIBILITY
        status: status.value,
        registrationStartDate: Timestamp.fromDate(registrationStartDate.value!), // 🔹 SIMPAN TANGGAL DAFTAR
        registrationEndDate: Timestamp.fromDate(registrationEndDate.value!), // 🔹 SIMPAN TANGGAL DAFTAR
        startDate: Timestamp.fromDate(startDate.value!),
        endDate: Timestamp.fromDate(endDate.value!),
      );

      if (competitionData == null) {
        await ref.set(newData.toFirestore());
        if (context.mounted) {
          NotificationWidget(title: tr('success'), description: tr('data_saved_successfully')).success(context);
          AppNavigation.goBack(context: context);
        }
      } else {
        await ref.set(newData.toFirestore(), SetOptions(merge: true));
        if (context.mounted) {
          NotificationWidget(title: tr('success'), description: 'Event updated successfully').success(context);
          AppNavigation.goBack(context: context);
        }
      }
    } catch (e) {
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Failed to save event: $e').error(context);
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    organizerController.dispose();
    maxParticipantsController.dispose();
    feeController.dispose();
    prizePoolController.dispose();
    searchAdminController.dispose();
    _debounceTimer?.cancel();
    super.onClose();
  }
}
