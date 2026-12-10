import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/marketplace/competition/competition_stage_model.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../controllers/public_competition_stages_controller.dart';
import 'public_competition_stage_form_screen.dart';

class PublicCompetitionStagesScreen extends StatefulWidget {
  final PublicCompetitionModel competition;
  const PublicCompetitionStagesScreen({super.key, required this.competition});

  @override
  State<PublicCompetitionStagesScreen> createState() => _PublicCompetitionStagesScreenState();
}

class _PublicCompetitionStagesScreenState extends State<PublicCompetitionStagesScreen> {
  late PublicCompetitionStagesController controller;

  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _softDivider = Colors.grey.shade200;

  @override
  void initState() {
    super.initState();
    controller = Get.put(PublicCompetitionStagesController(competition: widget.competition), tag: widget.competition.id);
  }

  @override
  void dispose() {
    Get.delete<PublicCompetitionStagesController>(tag: widget.competition.id);
    super.dispose();
  }

  String _getPrereqName(String? prereqId) {
    if (prereqId == null) return 'None';
    final p = controller.stages.firstWhereOrNull((s) => s.id == prereqId);
    return p != null ? 'Stage ${p.stageOrder}' : 'Unknown';
  }

  String _getRoomMethodLabel(String method) {
    switch (method) {
      case 'self_select':
        return 'Custom Room';
      case 'admin_assigned':
        return 'Admin Assgn.';
      case 'auto':
      default:
        return 'Auto Match';
    }
  }

  void _navigateToForm({int? existingIndex}) {
    // 🔹 GUNAKAN PUSHSCREEN DARI KONFIGURASI ROUTER ANDA
    pushScreen(
      context: context,
      widget: PublicCompetitionStageFormScreen(
        competitionId: widget.competition.id!,
        existingStage: existingIndex != null ? controller.stages[existingIndex] : null,
        existingStagesList: controller.stages,
        newStageOrder: controller.stages.length + 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
        title: Text(
          'STAGES: ${widget.competition.title?.toUpperCase()}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Event Stages Configuration',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primarySoft,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () => _navigateToForm(),
                      icon: const Icon(Remix.add_line, size: 16, color: Colors.white),
                      label: const Text(
                        'Add Stage',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value && controller.stages.isEmpty) {
                      return const LoadingAnimationWidget();
                    }

                    if (controller.stages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Remix.route_line, size: 48, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text('No stages defined yet.', style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
                          ],
                        ),
                      );
                    }

                    return ReorderableListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: controller.stages.length,
                      buildDefaultDragHandles: false,
                      onReorder: controller.reorderStages,
                      proxyDecorator: (child, index, animation) {
                        return Material(
                          elevation: 10,
                          color: Colors.transparent,
                          shadowColor: _primarySoft.withOpacity(0.3),
                          child: child,
                        );
                      },
                      itemBuilder: (context, index) {
                        final stage = controller.stages[index];
                        return Container(
                          key: ValueKey(stage.id),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _softDivider),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Row(
                            children: [
                              ReorderableDragStartListener(
                                index: index,
                                child: Icon(Remix.draggable, color: Colors.grey.shade400, size: 24),
                              ),
                              const SizedBox(width: 12),

                              if (stage.imageUrl != null && stage.imageUrl!.isNotEmpty)
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    image: DecorationImage(image: NetworkImage(stage.imageUrl!), fit: BoxFit.cover),
                                  ),
                                )
                              else
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: _primarySoft.withOpacity(0.1)),
                                  child: Center(
                                    child: Text(
                                      '${stage.stageOrder}',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _primarySoft),
                                    ),
                                  ),
                                ),

                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Stage ${stage.stageOrder}: ${stage.title}',
                                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                                        ),

                                        if (stage.isTeamBased == true) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(4)),
                                            child: Text(
                                              'SQUAD',
                                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.blue.shade600),
                                            ),
                                          ),
                                        ],

                                        if (stage.isMultiplayer == true) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(color: stage.isBattleRoyale == true ? Colors.red.shade50 : Colors.indigo.shade50, borderRadius: BorderRadius.circular(4)),
                                            child: Text(
                                              stage.isBattleRoyale == true ? 'BATTLE ROYALE' : 'ARENA',
                                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: stage.isBattleRoyale == true ? Colors.red.shade600 : Colors.indigo.shade600),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),

                                    if (stage.requirePreviousStage == true)
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: Colors.orange.shade200),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Remix.lock_line, size: 10, color: Colors.orange.shade700),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Req: ${_getPrereqName(stage.prerequisiteStageId)}',
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.orange.shade700),
                                            ),
                                          ],
                                        ),
                                      )
                                    else
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 6),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: Colors.green.shade200),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Remix.lock_unlock_line, size: 10, color: Colors.green.shade700),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Free Entry',
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.green.shade700),
                                            ),
                                          ],
                                        ),
                                      ),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        if (stage.isTeamBased == true) ...[
                                          Icon(Remix.team_line, size: 12, color: Colors.blue.shade600),
                                          Text(
                                            '${stage.teamSize ?? '∞'} P/Team',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.blue.shade600),
                                          ),
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                        ],

                                        if (stage.isMultiplayer == true) ...[
                                          Icon(Remix.sword_line, size: 12, color: Colors.indigo.shade600),
                                          Text(
                                            '${stage.roomCapacity ?? '∞'} Cap/Room',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.indigo.shade600),
                                          ),
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                          Text(
                                            _getRoomMethodLabel(CompetitionStageModel.roomAssignmentMethodString(stage.roomAssignmentMethod) ?? 'auto'),
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.indigo.shade600),
                                          ),
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                        ],

                                        if (stage.numberOfQuestion != null) ...[
                                          Icon(Remix.question_answer_line, size: 12, color: Colors.blue.shade600),
                                          Text(
                                            '${stage.numberOfQuestion} Qs',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.blue.shade600),
                                          ),
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                        ],

                                        Text('Rule: ${AppHelper.translate(CompetitionStageModel.passingCriteriaTypeString(stage.passingCriteriaType) ?? '').toTitleCase()}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),

                                        if (stage.passingQuota != null) ...[
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                          Text(
                                            'Quota: ${stage.passingQuota}',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _primarySoft),
                                          ),
                                        ],

                                        if (stage.disableScreenshot == true || stage.enableSuspiciousActivity == true || stage.enableAiObjectDetection == true) ...[
                                          Text('•', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                                          Icon(Remix.shield_check_line, size: 12, color: Colors.teal.shade600),
                                          Text(
                                            'Secured',
                                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.teal.shade600),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Remix.edit_line, size: 18, color: Colors.grey.shade500),
                                    onPressed: () => _navigateToForm(existingIndex: index),
                                  ),
                                  IconButton(
                                    icon: const Icon(Remix.delete_bin_line, size: 18, color: Colors.red),
                                    onPressed: () {
                                      NotificationWidget(title: 'Delete Stage', description: 'Are you sure?').deleteAlert(
                                        context: context,
                                        onConfirm: () async => await controller.deleteStageAndReindex(stage.id!, context),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
