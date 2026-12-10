import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/model/marketplace/competition/competition_stage_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/widget/notification_widget.dart';

import 'public_competition_stages_controller.dart';

class PublicCompetitionStageFormController extends GetxController {
  final String competitionId;
  final CompetitionStageModel? existingStage;
  final List<CompetitionStageModel> existingStagesList;
  final int newStageOrder;

  PublicCompetitionStageFormController({
    required this.competitionId,
    this.existingStage,
    required this.existingStagesList,
    required this.newStageOrder,
  });

  final dbRefs = Get.find<FirestoreReferences>();
  final isLoading = RxBool(false);

  // Form Controllers
  late TextEditingController titleCtrl;
  late TextEditingController descCtrl;
  late TextEditingController startTokenCtrl;
  late TextEditingController endTokenCtrl;
  late TextEditingController quotaCtrl;
  late TextEditingController minScoreCtrl;
  late TextEditingController numQuestionCtrl;
  late TextEditingController durationCtrl;
  late TextEditingController teamSizeCtrl;
  late TextEditingController roomCapacityCtrl;
  late TextEditingController numRoomsCtrl;
  late TextEditingController suspToleranceCtrl;
  late TextEditingController aiObjToleranceCtrl;

  final RxList<String> selectedQuestionIds = <String>[].obs;

  // 🔹 STATE BARU: Allowed Platform
  final RxList<String> selectedPlatforms = <String>['web', 'android', 'ios', 'windows'].obs;

  // Form Reactive States (Menggunakan Enum)
  final Rx<StageStatus> status = StageStatus.pending.obs;
  final Rx<PassingCriteriaType> selectedCriteria = PassingCriteriaType.global_score.obs;
  final RxBool requirePrev = false.obs;
  final RxnString selectedPrereqId = RxnString();

  // State Tim (Menggunakan Enum)
  final RxBool isTeamBased = false.obs;
  final Rx<TeamScoringMethod> teamScoringMethod = TeamScoringMethod.average.obs;
  final Rx<TeamAssignmentMethod> teamAssignmentMethod = TeamAssignmentMethod.auto.obs;

  // State Room / Arena (Menggunakan Enum)
  final RxBool isMultiplayer = false.obs;
  final RxBool isBattleRoyale = false.obs;
  final Rx<RoomAssignmentMethod> roomAssignmentMethod = RoomAssignmentMethod.auto.obs;

  // State Keamanan / Proctoring
  final RxBool disableScreenshot = false.obs;
  final RxBool enableSuspicious = false.obs;
  final RxBool enableAiObj = false.obs;
  final RxBool needsFaceVerification = false.obs;

  final Rxn<XFile> tempImage = Rxn<XFile>();
  final RxString tempImageUrl = ''.obs;

  // State Tanggal
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);

  List<CompetitionStageModel> availablePrereqs = [];

  @override
  void onInit() {
    super.onInit();

    titleCtrl = TextEditingController(text: existingStage?.title);
    descCtrl = TextEditingController(text: existingStage?.description);
    startTokenCtrl = TextEditingController(text: existingStage?.startToken);
    endTokenCtrl = TextEditingController(text: existingStage?.endToken);
    quotaCtrl = TextEditingController(text: existingStage?.passingQuota?.toString());
    minScoreCtrl = TextEditingController(text: existingStage?.minimumScore?.toString());
    numQuestionCtrl = TextEditingController(text: existingStage?.numberOfQuestion?.toString());
    durationCtrl = TextEditingController(text: existingStage?.durationMinutes?.toString());
    teamSizeCtrl = TextEditingController(text: existingStage?.teamSize?.toString());
    roomCapacityCtrl = TextEditingController(text: existingStage?.roomCapacity?.toString());
    numRoomsCtrl = TextEditingController(text: existingStage?.numberOfRooms?.toString());
    suspToleranceCtrl = TextEditingController(text: existingStage?.suspiciousTolerance?.toString());
    aiObjToleranceCtrl = TextEditingController(text: existingStage?.aiObjectTolerance?.toString());

    status.value = existingStage?.status ?? StageStatus.pending;
    selectedCriteria.value = existingStage?.passingCriteriaType ?? PassingCriteriaType.global_score;
    requirePrev.value = existingStage?.requirePreviousStage ?? false;
    selectedPrereqId.value = existingStage?.prerequisiteStageId;

    isTeamBased.value = existingStage?.isTeamBased ?? false;
    teamScoringMethod.value = existingStage?.teamScoringMethod ?? TeamScoringMethod.average;
    teamAssignmentMethod.value = existingStage?.teamAssignmentMethod ?? TeamAssignmentMethod.auto;

    isMultiplayer.value = existingStage?.isMultiplayer ?? false;
    isBattleRoyale.value = existingStage?.isBattleRoyale ?? false;
    roomAssignmentMethod.value = existingStage?.roomAssignmentMethod ?? RoomAssignmentMethod.auto;

    disableScreenshot.value = existingStage?.disableScreenshot ?? false;
    enableSuspicious.value = existingStage?.enableSuspiciousActivity ?? false;
    enableAiObj.value = existingStage?.enableAiObjectDetection ?? false;
    needsFaceVerification.value = existingStage?.needsFaceVerification ?? false;
    tempImageUrl.value = existingStage?.imageUrl ?? '';

    if (existingStage?.questionIds != null) {
      selectedQuestionIds.assignAll(existingStage!.questionIds!);
    }

    // 🔹 LOAD DATA PLATFORM
    if (existingStage?.supportedPlatforms != null && existingStage!.supportedPlatforms!.isNotEmpty) {
      List<String> cleanPlatforms = [];
      for (var p in existingStage!.supportedPlatforms!) {
        String lower = p.toLowerCase();
        if (lower.contains('web')) {
          cleanPlatforms.add('web');
        } else if (lower.contains('android')) {
          cleanPlatforms.add('android');
        } else if (lower.contains('ios') || lower.contains('apple')) {
          cleanPlatforms.add('ios');
        } else if (lower.contains('windows')) {
          cleanPlatforms.add('windows');
        }
      }
      selectedPlatforms.assignAll(cleanPlatforms.toSet().toList());
    }

    if (existingStage?.startDate != null) {
      startDate.value = existingStage!.startDate!.toDate();
    }
    if (existingStage?.endDate != null) {
      endDate.value = existingStage!.endDate!.toDate();
    }

    availablePrereqs = existingStagesList.where((s) => s.id != existingStage?.id).toList();
  }

  // 🔹 FUNGSI TOGGLE PLATFORM
  void togglePlatform(String platform) {
    if (selectedPlatforms.contains(platform)) {
      selectedPlatforms.remove(platform);
    } else {
      selectedPlatforms.add(platform);
    }
  }

  void generateToken(TextEditingController ctrl) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random();
    String token = String.fromCharCodes(Iterable.generate(6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))));
    ctrl.text = token;
  }

  Future<void> pickDate(BuildContext context, {required bool isStart}) async {
    final existingDateTime = isStart ? startDate.value : endDate.value;
    final initialDate = existingDateTime ?? DateTime.now();
    final initialTime = existingDateTime != null ? TimeOfDay.fromDateTime(existingDateTime) : TimeOfDay.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      if (!context.mounted) return;

      final pickedTime = await showTimePicker(
        context: context,
        initialTime: initialTime,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFFE56A63),
                onPrimary: Colors.white,
                onSurface: Colors.black87,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        final finalDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        if (isStart) {
          startDate.value = finalDateTime;
        } else {
          endDate.value = finalDateTime;
        }
      }
    }
  }

  Future<String?> _uploadImage(XFile image) async {
    String fileName = '${DateTime.now().millisecondsSinceEpoch}_stage.jpg';
    String uploadPath = 'competitions/stages/$fileName';
    final task = await StorageService.uploadFile(file: image, path: uploadPath, contentType: 'image/jpeg');
    return task != null ? await task.ref.getDownloadURL() : null;
  }

  Future<void> saveStage(BuildContext context) async {
    if (titleCtrl.text.isEmpty) {
      NotificationWidget(title: 'Required', description: 'Title cannot be empty.').error(context);
      return;
    }
    if (requirePrev.value && selectedPrereqId.value == null) {
      NotificationWidget(title: 'Required', description: 'Please select a prerequisite stage.').error(context);
      return;
    }
    if (startDate.value == null || endDate.value == null) {
      NotificationWidget(title: 'Date Required', description: 'Please select start and end dates').error(context);
      return;
    }
    if (selectedPlatforms.isEmpty) {
      NotificationWidget(title: 'Platform Required', description: 'Please select at least one supported platform.').error(context);
      return;
    }

    isLoading.value = true;
    try {
      final ref = dbRefs.competitionStageRef(competitionId);
      DocumentReference docRef = existingStage?.id != null ? ref.doc(existingStage!.id) : ref.doc();

      String? finalImageUrl = existingStage?.imageUrl;
      if (tempImage.value != null) {
        finalImageUrl = await _uploadImage(tempImage.value!);
      }

      final newStage = CompetitionStageModel(
        id: docRef.id,
        competitionId: competitionId,
        stageOrder: existingStage?.stageOrder ?? newStageOrder,
        title: titleCtrl.text,
        description: descCtrl.text,
        imageUrl: finalImageUrl,

        status: status.value,

        startDate: startDate.value != null ? Timestamp.fromDate(startDate.value!) : null,
        endDate: endDate.value != null ? Timestamp.fromDate(endDate.value!) : null,

        passingCriteriaType: selectedCriteria.value,
        minimumScore: double.tryParse(minScoreCtrl.text),
        passingQuota: int.tryParse(quotaCtrl.text),
        requirePreviousStage: requirePrev.value,
        prerequisiteStageId: requirePrev.value ? selectedPrereqId.value : null,

        startToken: startTokenCtrl.text.trim().isNotEmpty ? startTokenCtrl.text.trim() : null,
        endToken: endTokenCtrl.text.trim().isNotEmpty ? endTokenCtrl.text.trim() : null,

        numberOfQuestion: int.tryParse(numQuestionCtrl.text),
        durationMinutes: int.tryParse(durationCtrl.text),
        questionIds: selectedQuestionIds.isNotEmpty ? selectedQuestionIds.toList() : null,

        isTeamBased: isTeamBased.value,
        teamSize: isTeamBased.value ? int.tryParse(teamSizeCtrl.text) : null,
        teamScoringMethod: isTeamBased.value ? teamScoringMethod.value : null,
        teamAssignmentMethod: isTeamBased.value ? teamAssignmentMethod.value : null,

        isMultiplayer: isMultiplayer.value,
        isBattleRoyale: isMultiplayer.value ? isBattleRoyale.value : false,
        roomCapacity: isMultiplayer.value ? int.tryParse(roomCapacityCtrl.text) : null,
        numberOfRooms: isMultiplayer.value ? int.tryParse(numRoomsCtrl.text) : null,
        roomAssignmentMethod: isMultiplayer.value ? roomAssignmentMethod.value : RoomAssignmentMethod.auto,

        disableScreenshot: disableScreenshot.value,
        enableSuspiciousActivity: enableSuspicious.value,
        suspiciousTolerance: enableSuspicious.value ? int.tryParse(suspToleranceCtrl.text) : null,
        enableAiObjectDetection: enableAiObj.value,
        aiObjectTolerance: enableAiObj.value ? int.tryParse(aiObjToleranceCtrl.text) : null,
        needsFaceVerification: needsFaceVerification.value,

        // 🔹 SIMPAN DATA PLATFORM
        supportedPlatforms: selectedPlatforms.toSet().toList(),
      );

      await docRef.set(newStage.toFirestore(), SetOptions(merge: true));

      final parentController = Get.find<PublicCompetitionStagesController>(tag: competitionId);
      await parentController.loadStages();

      if (context.mounted) {
        NotificationWidget(title: 'Success', description: 'Stage saved successfully.').success(context);
        AppNavigation.goBack(context: context);
      }
    } catch (e) {
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Failed to save stage: $e').error(context);
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    startTokenCtrl.dispose();
    endTokenCtrl.dispose();
    quotaCtrl.dispose();
    minScoreCtrl.dispose();
    numQuestionCtrl.dispose();
    durationCtrl.dispose();
    teamSizeCtrl.dispose();
    roomCapacityCtrl.dispose();
    numRoomsCtrl.dispose();
    suspToleranceCtrl.dispose();
    aiObjToleranceCtrl.dispose();
    super.onClose();
  }
}
