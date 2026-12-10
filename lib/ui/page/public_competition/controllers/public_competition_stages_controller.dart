import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/marketplace/competition/competition_stage_model.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/notification_widget.dart';

class PublicCompetitionStagesController extends GetxController {
  final PublicCompetitionModel competition;
  PublicCompetitionStagesController({required this.competition});

  final dbRefs = Get.find<FirestoreReferences>();

  final RxList<CompetitionStageModel> stages = <CompetitionStageModel>[].obs;
  final isLoading = RxBool(false);

  @override
  void onInit() {
    super.onInit();
    loadStages();
  }

  Future<void> loadStages() async {
    isLoading.value = true;
    try {
      final snap = await dbRefs.competitionStageRef(competition.id!).get();
      List<CompetitionStageModel> loadedStages = snap.docs.map((doc) => CompetitionStageModel.fromFirestore(doc)).toList();

      loadedStages.sort((a, b) => (a.stageOrder ?? 0).compareTo(b.stageOrder ?? 0));
      stages.assignAll(loadedStages);
    } catch (e) {
      debugPrint("Error loading stages: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // 🔹 FUNGSI BARU: Drag & Drop Reorder
  Future<void> reorderStages(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    // Pindahkan item di UI secara instan agar terasa responsif
    final stage = stages.removeAt(oldIndex);
    stages.insert(newIndex, stage);

    // Update nilai stageOrder secara berurutan
    for (int i = 0; i < stages.length; i++) {
      stages[i] = stages[i].copyWith(stageOrder: i + 1);
    }

    // Tembak perubahan ke Firestore di background menggunakan Batch
    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();
      for (var s in stages) {
        if (s.id != null) {
          final ref = dbRefs.competitionStageRef(competition.id!).doc(s.id);
          batch.update(ref, {'stage_order': s.stageOrder});
        }
      }
      await batch.commit();
    } catch (e) {
      debugPrint("Error reordering stages: $e");
      // Jika gagal, kembalikan ke urutan dari server
      await loadStages();
    }
  }

  Future<void> deleteStageAndReindex(String stageId, BuildContext context) async {
    isLoading.value = true;
    try {
      final ref = dbRefs.competitionStageRef(competition.id!);
      await ref.doc(stageId).delete();

      final snap = await ref.get();
      List<CompetitionStageModel> remainingStages = snap.docs.map((doc) => CompetitionStageModel.fromFirestore(doc)).toList();
      remainingStages.sort((a, b) => (a.stageOrder ?? 0).compareTo(b.stageOrder ?? 0));

      WriteBatch batch = FirebaseFirestore.instance.batch();
      int newOrder = 1;
      for (var stage in remainingStages) {
        if (stage.id != null) {
          batch.update(ref.doc(stage.id), {'stage_order': newOrder});
          newOrder++;
        }
      }

      await batch.commit();
      await loadStages();

      if (context.mounted) {
        NotificationWidget(title: 'Deleted', description: 'Stage deleted and re-indexed.').success(context);
      }
    } catch (e) {
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Failed to delete stage: $e').error(context);
      }
    } finally {
      isLoading.value = false;
    }
  }
}
