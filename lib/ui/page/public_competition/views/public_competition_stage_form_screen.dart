import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/marketplace/competition/competition_stage_model.dart';
import 'package:teraschool/service/service.dart';
import 'package:teraschool/ui/sheet/sheet.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/widget/modal_sheet_widget.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';

import 'package:teraschool/routes/go_routes_config.dart';
import 'public_competition_stage_question_screen.dart';
import '../controllers/public_competition_stage_form_controller.dart';

class PublicCompetitionStageFormScreen extends StatefulWidget {
  final String competitionId;
  final CompetitionStageModel? existingStage;
  final List<CompetitionStageModel> existingStagesList;
  final int newStageOrder;

  const PublicCompetitionStageFormScreen({
    super.key,
    required this.competitionId,
    this.existingStage,
    required this.existingStagesList,
    required this.newStageOrder,
  });

  @override
  State<PublicCompetitionStageFormScreen> createState() => _PublicCompetitionStageFormScreenState();
}

class _PublicCompetitionStageFormScreenState extends State<PublicCompetitionStageFormScreen> {
  late PublicCompetitionStageFormController controller;

  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _accentGlow = const Color(0xFFE56A63).withValues(alpha: 0.15);
  final Color _softDivider = Colors.grey.shade200;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      PublicCompetitionStageFormController(
        competitionId: widget.competitionId,
        existingStage: widget.existingStage,
        existingStagesList: widget.existingStagesList,
        newStageOrder: widget.newStageOrder,
      ),
    );
  }

  @override
  void dispose() {
    Get.delete<PublicCompetitionStageFormController>();
    super.dispose();
  }

  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Remix.information_fill, color: _primarySoft, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 500, maxWidth: 500),
            child: Text(
              content,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.5, fontWeight: FontWeight.w400),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: _primarySoft.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Understood',
                style: TextStyle(color: _primarySoft, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLabelWithInfo(String label, {String? infoTitle, String? infoDesc}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        if (infoTitle != null && infoDesc != null) ...[
          const SizedBox(width: 6),
          InkWell(
            onTap: () => _showInfoDialog(infoTitle, infoDesc),
            borderRadius: BorderRadius.circular(50),
            child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
          ),
        ],
      ],
    );
  }

  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, int maxLines = 1, String? hint, String? infoTitle, String? infoDesc}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithInfo(title, infoTitle: infoTitle, infoDesc: infoDesc),
        const SizedBox(height: 6),
        SizedBox(
          height: maxLines == 1 ? 45 : null,
          child: TextFormField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: AppDecoration.inputTextStyle(context),
            decoration: AppDecoration.customInputDecoration(
              context,
              hintText: hint ?? 'Enter $title...',
              borderRadius: 8,
              bgColor: const Color(0xFFF9FAFB),
            ).copyWith(isDense: true),
          ),
        ),
      ],
    );
  }

  Widget _buildTokenField({required TextEditingController ctrl, required String title, required String infoTitle, required String infoDesc}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithInfo(title, infoTitle: infoTitle, infoDesc: infoDesc),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 45,
                child: TextFormField(
                  controller: ctrl,
                  style: const TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                  decoration: AppDecoration.customInputDecoration(
                    context,
                    hintText: 'Empty to Auto-gen',
                    borderRadius: 8,
                    bgColor: const Color(0xFFF9FAFB),
                  ).copyWith(isDense: true),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: () => controller.generateToken(ctrl),
              icon: Icon(Remix.refresh_line, size: 18, color: _primarySoft),
            ),
          ],
        ),
      ],
    );
  }

  Widget _datePickerField(String title, bool isStart) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabelWithInfo(title),
        const SizedBox(height: 6),
        Obx(() {
          final dateObj = isStart ? controller.startDate.value : controller.endDate.value;
          final dateStr = dateObj != null ? DateFormat('dd MMM yyyy, HH:mm').format(dateObj) : 'Select Date & Time';

          return InkWell(
            onTap: () => controller.pickDate(context, isStart: isStart),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 45,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _softDivider),
              ),
              child: Row(
                children: [
                  Icon(Remix.time_line, size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 10),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 13,
                      color: dateObj != null ? Colors.black87 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // 🔹 WIDGET BARU: ANIMATED CHIPS UNTUK PLATFORMS
  Widget _buildPlatformChips() {
    final platforms = [
      {'key': 'web', 'label': 'Web Browser'},
      {'key': 'android', 'label': 'Android App'},
      {'key': 'ios', 'label': 'iOS App'},
      {'key': 'windows', 'label': 'Windows App'},
    ];

    return Obx(
      () => Wrap(
        spacing: 10,
        runSpacing: 10,
        children: platforms.map((p) {
          final String key = p['key'] as String;
          final String label = p['label'] as String;

          final isSelected = controller.selectedPlatforms.map((e) => e.toLowerCase()).contains(key);

          return InkWell(
            onTap: () => controller.togglePlatform(key),
            borderRadius: BorderRadius.circular(30),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? _primarySoft : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: isSelected ? _primarySoft : _softDivider),
                boxShadow: isSelected ? [BoxShadow(color: _accentGlow, blurRadius: 8, offset: const Offset(0, 3))] : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSelected ? Remix.check_line : Remix.checkbox_blank_circle_line,
                    size: 14,
                    color: isSelected ? Colors.white : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFuturisticImageUploader() {
    return Center(
      child: Obx(() {
        final hasImage = controller.tempImageUrl.value.isNotEmpty || controller.tempImage.value != null;
        return InkWell(
          onTap: () => showModalBottom(
            context: context,
            child: ImagePickerSheet(
              cameraTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.camera, context: context);
                if (getImage != null) controller.tempImage.value = getImage;
              },
              galleryTap: () async {
                Navigator.pop(context);
                var getImage = await StorageService.getImage(source: ImageSource.gallery, context: context);
                if (getImage != null) controller.tempImage.value = getImage;
              },
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              color: hasImage ? Colors.transparent : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: hasImage ? _primarySoft.withValues(alpha: 0.5) : _softDivider, width: 2),
              boxShadow: hasImage ? [BoxShadow(color: _accentGlow, blurRadius: 20, offset: const Offset(0, 8))] : [],
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: controller.tempImage.value != null
                        ? (kIsWeb ? Image.network(controller.tempImage.value!.path, fit: BoxFit.cover, width: 150, height: 150) : Image.file(File(controller.tempImage.value!.path), fit: BoxFit.cover, width: 150, height: 150))
                        : Image.network(controller.tempImageUrl.value, fit: BoxFit.cover, width: 150, height: 150),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Remix.image_add_line, color: _primarySoft, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload Banner',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
          ),
        );
      }),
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
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_line),
          onPressed: () => AppNavigation.goBack(context: context),
        ),
        title: Text(
          widget.existingStage == null ? 'CREATE NEW STAGE' : 'EDIT STAGE ${widget.existingStage!.stageOrder}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            physics: const BouncingScrollPhysics(),
            child: Container(
              margin: const EdgeInsets.only(bottom: 40),
              padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 30 : 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10)),
                ],
                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Remix.git_commit_line, color: _primarySoft, size: 20),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Stage Configuration',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                            ),
                            Text('Configure stage details, matchmaking, and rules.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  _buildFuturisticImageUploader(),
                  const SizedBox(height: 24),

                  _futuristicInputField('Stage Title', controller.titleCtrl),
                  const SizedBox(height: 12),
                  _futuristicInputField('Description', controller.descCtrl, maxLines: 3),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(child: _datePickerField('Start Date', true)),
                      const SizedBox(width: 16),
                      Expanded(child: _datePickerField('End Date', false)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 🔹 INPUT BARU: PLATFORM SETTINGS
                  _buildLabelWithInfo(
                    'Supported Platforms',
                    infoTitle: 'Supported Platforms',
                    infoDesc: 'Pilih pada platform atau jenis perangkat apa saja stage ini dapat dikerjakan. Jika platform tertentu tidak dipilih, maka peserta yang mencoba masuk menggunakan perangkat tersebut akan tertolak oleh sistem.',
                  ),
                  const SizedBox(height: 8),
                  _buildPlatformChips(),
                  const SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabelWithInfo(
                        'Live Stage Status',
                        infoTitle: 'Stage Status',
                        infoDesc:
                            'Kontrol manual apakah peserta dapat mengakses stage ini:\n\n• Pending (Locked): Peserta tidak bisa memulai stage (meskipun tanggal start sudah lewat).\n• Active (Playing): Peserta diizinkan mengerjakan stage.\n• Finished (Closed): Stage telah ditutup dan sesi selesai.',
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 45,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: _softDivider),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: Obx(
                            () => DropdownButton<StageStatus>(
                              isExpanded: true,
                              value: controller.status.value,
                              onChanged: (v) => controller.status.value = v!,
                              items: const [
                                DropdownMenuItem(
                                  value: StageStatus.pending,
                                  child: Text('Pending (Locked)', style: TextStyle(fontSize: 13, color: Colors.orange)),
                                ),
                                DropdownMenuItem(
                                  value: StageStatus.active,
                                  child: Text('Active (Playing)', style: TextStyle(fontSize: 13, color: Colors.green)),
                                ),
                                DropdownMenuItem(
                                  value: StageStatus.finished,
                                  child: Text('Finished (Closed)', style: TextStyle(fontSize: 13, color: Colors.red)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ==============================
                  // EXAM CONFIGURATION
                  // ==============================
                  Row(
                    children: [
                      const Text(
                        'EXAM CONFIGURATION',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showInfoDialog('Exam Configuration', 'Tentukan jumlah soal yang akan diujikan dan batasan waktu pengerjaan. Anda bisa memilih soal secara spesifik dari Bank Soal untuk ditampilkan di stage ini.'),
                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _softDivider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _futuristicInputField(
                                'Number of Questions',
                                controller.numQuestionCtrl,
                                type: TextInputType.number,
                                hint: 'e.g., 20',
                                infoTitle: 'Number of Questions',
                                infoDesc: 'Maksimal jumlah soal yang akan ditampilkan ke peserta. Kosongkan untuk menampilkan seluruh soal yang dipilih.',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _futuristicInputField(
                                'Duration (Minutes)',
                                controller.durationCtrl,
                                type: TextInputType.number,
                                hint: 'e.g., 60',
                                infoTitle: 'Exam Duration',
                                infoDesc: 'Durasi maksimal pengerjaan stage ini dalam satuan menit. Jika dikosongkan, sistem akan mengestimasi durasi otomatis berdasarkan jumlah soal (120 detik per soal).',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Questions Collection',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _softDivider),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                                child: Icon(Remix.question_answer_line, color: _primarySoft, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Obx(
                                  () => Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        controller.selectedQuestionIds.isEmpty ? 'No Questions Selected' : '${controller.selectedQuestionIds.length} Questions Selected',
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                      ),
                                      const SizedBox(height: 2),
                                      Text('Select specific questions from the bank.', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                                    ],
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primarySoft,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                onPressed: () {
                                  pushScreen(
                                    context: context,
                                    widget: PublicCompetitionStageQuestionScreen(
                                      questions: controller.selectedQuestionIds.toList(),
                                      onSave: (updatedIds) {
                                        controller.selectedQuestionIds.assignAll(updatedIds.map((e) => e.toString()));
                                      },
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Manage',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ==============================
                  // TEAM CONFIGURATION
                  // ==============================
                  Row(
                    children: [
                      const Text(
                        'TEAM CONFIGURATION',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showInfoDialog('Team Configuration', 'Aktifkan jika kompetisi ini mengharuskan peserta bekerja sama dalam satu regu/tim (misal: Cerdas Cermat). Nilai akan diakumulasikan sebagai nilai Tim.'),
                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _softDivider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.team_line, size: 18, color: Colors.blue.shade400),
                                const SizedBox(width: 8),
                                const Text(
                                  'Team-based Stage',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: Colors.blue.shade400, value: controller.isTeamBased.value, onChanged: (v) => controller.isTeamBased.value = v)),
                          ],
                        ),
                        Obx(() {
                          if (!controller.isTeamBased.value) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1, color: _softDivider),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _futuristicInputField('Members per Team', controller.teamSizeCtrl, type: TextInputType.number, hint: 'e.g., 3'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildLabelWithInfo(
                                          'Team Scoring Method',
                                          infoTitle: 'Team Scoring Method',
                                          infoDesc: 'Bagaimana skor akhir tim dihitung?\n\n• Average: Rata-rata nilai semua anggota.\n• Total Sum: Gabungan seluruh nilai anggota.\n• Highest: Mengambil nilai tertinggi dari salah satu anggota saja.',
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          height: 45,
                                          padding: const EdgeInsets.symmetric(horizontal: 14),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF9FAFB),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: _softDivider),
                                          ),
                                          child: DropdownButtonHideUnderline(
                                            child: DropdownButton<TeamScoringMethod>(
                                              isExpanded: true,
                                              value: controller.teamScoringMethod.value,
                                              onChanged: (v) => controller.teamScoringMethod.value = v!,
                                              items: const [
                                                DropdownMenuItem(
                                                  value: TeamScoringMethod.average,
                                                  child: Text('Average of Members', style: TextStyle(fontSize: 13)),
                                                ),
                                                DropdownMenuItem(
                                                  value: TeamScoringMethod.sum,
                                                  child: Text('Total Sum Score', style: TextStyle(fontSize: 13)),
                                                ),
                                                DropdownMenuItem(
                                                  value: TeamScoringMethod.highest,
                                                  child: Text('Highest Member Only', style: TextStyle(fontSize: 13)),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLabelWithInfo(
                                    'Team Assignment Method',
                                    infoTitle: 'Team Assignment',
                                    infoDesc: 'Bagaimana peserta dibagi ke dalam tim?\n\n• Auto Random: Sistem mengacak peserta ke dalam tim.\n• Self-Select: Peserta dapat membuat atau memilih tim sendiri.\n• Admin Assigned: Panitia yang menentukan anggota setiap tim.',
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: _softDivider),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<TeamAssignmentMethod>(
                                        isExpanded: true,
                                        value: controller.teamAssignmentMethod.value,
                                        onChanged: (v) => controller.teamAssignmentMethod.value = v!,
                                        items: const [
                                          DropdownMenuItem(
                                            value: TeamAssignmentMethod.auto,
                                            child: Text('Auto / Random Matchmaking', style: TextStyle(fontSize: 13)),
                                          ),
                                          DropdownMenuItem(
                                            value: TeamAssignmentMethod.self_select,
                                            child: Text('Self-Select (Custom Team)', style: TextStyle(fontSize: 13)),
                                          ),
                                          DropdownMenuItem(
                                            value: TeamAssignmentMethod.admin_assigned,
                                            child: Text('Admin Assigned Only', style: TextStyle(fontSize: 13)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ==============================
                  // MATCHMAKING & ROOMS
                  // ==============================
                  Row(
                    children: [
                      const Text(
                        'MATCHMAKING & ROOMS',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showInfoDialog('Matchmaking & Arena', 'Fitur ini membagi peserta ke dalam beberapa "Ruangan (Room)" ujian secara live, layaknya lobi game E-Sports. Sangat cocok untuk Live Quiz atau Battle Royale.'),
                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _softDivider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.sword_line, size: 18, color: Colors.indigo.shade400),
                                const SizedBox(width: 8),
                                const Text(
                                  'Enable Multiplayer Arena',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: Colors.indigo.shade400, value: controller.isMultiplayer.value, onChanged: (v) => controller.isMultiplayer.value = v)),
                          ],
                        ),
                        Obx(() {
                          if (!controller.isMultiplayer.value) return const SizedBox.shrink();
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1, color: _softDivider),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Remix.skull_2_line, size: 18, color: Colors.red.shade400),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Battle Royale Rules',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: () => _showInfoDialog('Battle Royale', 'Jika aktif, peserta yang nilainya turun paling bawah (atau salah menjawab) dapat dieliminasi secara langsung di tengah-tengah pertandingan live.'),
                                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                                      ),
                                    ],
                                  ),
                                  Obx(() => CupertinoSwitch(activeTrackColor: Colors.red.shade400, value: controller.isBattleRoyale.value, onChanged: (v) => controller.isBattleRoyale.value = v)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: _futuristicInputField('Capacity / Room', controller.roomCapacityCtrl, type: TextInputType.number)),
                                  const SizedBox(width: 12),
                                  Expanded(child: _futuristicInputField('Total Rooms', controller.numRoomsCtrl, type: TextInputType.number)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildLabelWithInfo(
                                'Room Assignment Method',
                                infoTitle: 'Room Assignment',
                                infoDesc: '• Auto Match: Sistem mengacak peserta ke room kosong otomatis.\n• Self-Select: Peserta bisa memilih atau membuat room sendiri.\n• Admin Assigned: Room ditentukan secara manual oleh panitia.',
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: _softDivider),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<RoomAssignmentMethod>(
                                    isExpanded: true,
                                    value: controller.roomAssignmentMethod.value,
                                    onChanged: (v) => controller.roomAssignmentMethod.value = v!,
                                    items: const [
                                      DropdownMenuItem(
                                        value: RoomAssignmentMethod.auto,
                                        child: Text('Auto / Random Matchmaking', style: TextStyle(fontSize: 13)),
                                      ),
                                      DropdownMenuItem(
                                        value: RoomAssignmentMethod.self_select,
                                        child: Text('Self-Select (Custom Room)', style: TextStyle(fontSize: 13)),
                                      ),
                                      DropdownMenuItem(
                                        value: RoomAssignmentMethod.admin_assigned,
                                        child: Text('Admin Assigned Only', style: TextStyle(fontSize: 13)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ==============================
                  // ENTRY RULES
                  // ==============================
                  const Text(
                    'ENTRY RULES & TOKENS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _softDivider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildTokenField(ctrl: controller.startTokenCtrl, title: 'Start Token', infoTitle: 'Start Token', infoDesc: 'Peserta membutuhkan kode token ini (atau scan QR code) untuk dapat memulai stage.'),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTokenField(ctrl: controller.endTokenCtrl, title: 'End Token', infoTitle: 'End Token', infoDesc: 'Peserta membutuhkan kode token ini untuk dapat mengumpulkan jawaban dan mengakhiri stage.'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Require Prerequisite Stage?',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                            ),
                            Obx(
                              () => CupertinoSwitch(
                                activeTrackColor: _primarySoft,
                                value: controller.requirePrev.value,
                                onChanged: (v) {
                                  controller.requirePrev.value = v;
                                  if (!v) controller.selectedPrereqId.value = null;
                                },
                              ),
                            ),
                          ],
                        ),
                        Obx(() {
                          if (!controller.requirePrev.value) return const SizedBox.shrink();
                          if (controller.availablePrereqs.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text('No other stages available to act as prerequisite.', style: TextStyle(fontSize: 12, color: Colors.red.shade400)),
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1, color: _softDivider),
                              ),
                              _buildLabelWithInfo('Select Prerequisite', infoTitle: 'Prerequisite Stage', infoDesc: 'Peserta harus LULUS dari stage prasyarat ini terlebih dahulu agar bisa membuka atau masuk ke stage yang sedang Anda buat ini.'),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: _softDivider),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    isExpanded: true,
                                    value: controller.selectedPrereqId.value,
                                    hint: const Text('Choose a stage...', style: TextStyle(fontSize: 13)),
                                    onChanged: (v) => controller.selectedPrereqId.value = v,
                                    items: controller.availablePrereqs
                                        .map(
                                          (s) => DropdownMenuItem(
                                            value: s.id,
                                            child: Text('Stage ${s.stageOrder} - ${s.title}', style: const TextStyle(fontSize: 13)),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ==============================
                  // PASSING CRITERIA
                  // ==============================
                  Row(
                    children: [
                      const Text(
                        'PASSING CRITERIA',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showInfoDialog(
                          'Passing Criteria',
                          'Aturan penentuan kelulusan peserta atau tim ke stage berikutnya:\n\n'
                              '• Global Minimum Score: Lulus otomatis jika mencapai batas nilai tertentu, tanpa dibatasi kuota.\n\n'
                              '• Global Top N Quota (By Score): Peserta diurutkan dari nilai tertinggi se-kompetisi, dan diambil sebanyak N kuota.\n\n'
                              '• Global Top N Quota (Score + Time): Sama seperti di atas, namun jika ada nilai yang seri, peserta dengan waktu pengerjaan tercepat akan menang.\n\n'
                              '• Arena Winner Takes All: Hanya juara 1 dari masing-masing Room/Arena yang akan lulus.\n\n'
                              '• Arena Top N Per Room: Mengambil N peserta/tim terbaik dari masing-masing Room/Arena.\n\n'
                              '• Final Stage: Stage penentuan terakhir untuk mencari 1 Juara Utama (Ultimate Winner) dalam kompetisi.',
                        ),
                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    final isTeam = controller.isTeamBased.value;

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _softDivider),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<PassingCriteriaType>(
                          isExpanded: true,
                          value: controller.selectedCriteria.value,
                          onChanged: (v) => controller.selectedCriteria.value = v!,
                          items: [
                            DropdownMenuItem(
                              value: PassingCriteriaType.global_score,
                              child: Text(isTeam ? 'Global: Minimum Team Score Required' : 'Global: Minimum Score Required', style: const TextStyle(fontSize: 13)),
                            ),
                            DropdownMenuItem(
                              value: PassingCriteriaType.global_quota,
                              child: Text(isTeam ? 'Global: Top N Teams (All Members Pass)' : 'Global: Top N Quota (By Score)', style: const TextStyle(fontSize: 13)),
                            ),
                            DropdownMenuItem(
                              value: PassingCriteriaType.global_quota_time_sorted,
                              child: Text(isTeam ? 'Global: Top N Teams (Score + Time)' : 'Global: Top N Quota (Score + Time)', style: const TextStyle(fontSize: 13)),
                            ),
                            DropdownMenuItem(
                              value: PassingCriteriaType.room_winner,
                              child: Text(isTeam ? 'Arena: Winning Team Takes All' : 'Arena: Room Winner Takes All', style: const TextStyle(fontSize: 13)),
                            ),
                            DropdownMenuItem(
                              value: PassingCriteriaType.room_quota,
                              child: Text(isTeam ? 'Arena: Top N Teams Per Room' : 'Arena: Top N Quota Per Room', style: const TextStyle(fontSize: 13)),
                            ),
                            DropdownMenuItem(
                              value: PassingCriteriaType.final_winner,
                              child: Text(isTeam ? 'Final Stage (1 Champion Team)' : 'Final Stage (1 Ultimate Winner)', style: const TextStyle(fontSize: 13)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),

                  Obx(() {
                    final criteria = controller.selectedCriteria.value;
                    final isTeam = controller.isTeamBased.value;

                    if (criteria == PassingCriteriaType.final_winner || criteria == PassingCriteriaType.room_winner) return const SizedBox.shrink();

                    return Row(
                      children: [
                        if (criteria == PassingCriteriaType.global_score) Expanded(child: _futuristicInputField('Min. Score Required', controller.minScoreCtrl, type: TextInputType.number)),

                        if (criteria == PassingCriteriaType.global_quota || criteria == PassingCriteriaType.global_quota_time_sorted || criteria == PassingCriteriaType.room_quota) ...[
                          Expanded(
                            child: _futuristicInputField(
                              criteria == PassingCriteriaType.room_quota ? (isTeam ? 'Passing Quota (N Teams Per Room)' : 'Passing Quota (N Persons Per Room)') : (isTeam ? 'Passing Quota (Total N Teams Global)' : 'Passing Quota (Total Persons Global)'),
                              controller.quotaCtrl,
                              type: TextInputType.number,
                              infoTitle: 'Passing Quota',
                              infoDesc: isTeam ? 'Masukkan jumlah TIM yang akan diluluskan. Semua individu yang tergabung di dalam tim tersebut akan otomatis lulus.' : 'Masukkan jumlah maksimal PESERTA yang akan diambil untuk lulus ke tahap selanjutnya.',
                            ),
                          ),
                        ],
                      ],
                    );
                  }),
                  const SizedBox(height: 24),

                  // ==============================
                  // PROCTORING SETTINGS
                  // ==============================
                  Row(
                    children: [
                      const Text(
                        'PROCTORING SECURITY',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _showInfoDialog('Proctoring Security', 'Fitur keamanan Anti-Cheat. Hanya aktif jika aplikasi peserta mendukung perizinan akses kamera dan pemblokiran tangkapan layar di level sistem.'),
                        child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFAFA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _softDivider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.screenshot_line, size: 18, color: Colors.grey.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'Block Screenshots',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => _showInfoDialog('Block Screenshots', 'Mencegah peserta mengambil tangkapan layar (screenshot) atau merekam layar selama ujian berlangsung. (Hanya bekerja maksimal pada aplikasi native Android/iOS).'),
                                  child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: _primarySoft, value: controller.disableScreenshot.value, onChanged: (v) => controller.disableScreenshot.value = v)),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: _softDivider),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.focus_3_line, size: 18, color: Colors.purple.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'Require Face Verification',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => _showInfoDialog('Require Face Verification', 'Mewajibkan peserta untuk melakukan verifikasi wajah (berdasarkan data biometrik yang didaftarkan) sebelum dapat memulai stage ini.'),
                                  child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: Colors.purple.shade600, value: controller.needsFaceVerification.value, onChanged: (v) => controller.needsFaceVerification.value = v)),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: _softDivider),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.window_line, size: 18, color: Colors.orange.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'Detect Tab Switch',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => _showInfoDialog('Detect Tab Switch', 'Mendeteksi jika peserta keluar dari layar aplikasi atau mencoba membuka browser/aplikasi lain saat ujian sedang berlangsung.'),
                                  child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: Colors.orange.shade600, value: controller.enableSuspicious.value, onChanged: (v) => controller.enableSuspicious.value = v)),
                          ],
                        ),
                        Obx(() {
                          if (!controller.enableSuspicious.value) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 12, bottom: 4),
                            child: _futuristicInputField('Tolerance (Max Switches)', controller.suspToleranceCtrl, type: TextInputType.number),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: _softDivider),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(Remix.ri_robot_2_line, size: 18, color: Colors.teal.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'AI Face Proctoring',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => _showInfoDialog('AI Face Proctoring', 'Menggunakan sistem deteksi kamera secara background untuk memverifikasi wajah peserta. Sistem akan memperingatkan jika wajah menghilang dari frame, atau ada lebih dari 1 wajah yang terekam layar.'),
                                  child: Icon(Remix.information_line, size: 14, color: Colors.grey.shade400),
                                ),
                              ],
                            ),
                            Obx(() => CupertinoSwitch(activeTrackColor: Colors.teal.shade600, value: controller.enableAiObj.value, onChanged: (v) => controller.enableAiObj.value = v)),
                          ],
                        ),
                        Obx(() {
                          if (!controller.enableAiObj.value) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: _futuristicInputField('Tolerance (Max Errors)', controller.aiObjToleranceCtrl, type: TextInputType.number),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // ---> TOMBOL DYNAMIC BUTTON <---
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: Obx(
                      () => DynamicButton(
                        onTap: controller.isLoading.value ? null : () => controller.saveStage(context),
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        isLoading: controller.isLoading.value,
                        builder: (isHovered) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.existingStage == null ? 'SAVE NEW STAGE' : 'UPDATE STAGE',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Remix.arrow_right_up_line, color: Colors.white, size: 16),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
