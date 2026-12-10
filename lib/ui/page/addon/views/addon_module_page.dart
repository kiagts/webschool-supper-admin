import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';
import '../../../../model/marketplace/addon/addon_pack.dart';
import '../../../../model/marketplace/addon/addon_roadmap.dart';
import '../controllers/addon_module_controller.dart';
import '../widgets/addon_import_dialog.dart';
import '../widgets/addon_ui.dart';
import '../widgets/arena_settings_dialog.dart';
import '../widgets/roadmap_step_picker.dart';
import 'addon_module_editor.dart';

/// Kelola materi sebuah addon: daftar materi (urutkan, aktif/nonaktif), tambah/edit JSON,
/// import banyak (JSON / zip), aset, dan Terbitkan versi.
class AddonModulePage extends StatefulWidget {
  final AddonModel addon;
  const AddonModulePage({super.key, required this.addon});

  @override
  State<AddonModulePage> createState() => _AddonModulePageState();
}

class _AddonModulePageState extends State<AddonModulePage> {
  late final AddonModuleController c;
  final RxInt _tab = 0.obs;

  @override
  void initState() {
    super.initState();
    c = Get.put(AddonModuleController(addon: widget.addon), tag: 'addon_mod_${widget.addon.id}');
  }

  @override
  void dispose() {
    _expanded.dispose();
    Get.delete<AddonModuleController>(tag: 'addon_mod_${widget.addon.id}');
    super.dispose();
  }

  bool get _isPackage => c.engine?.id == 'roadmap';

  /// Bab yang sedang dibuka (materinya terlihat).
  final ValueNotifier<Set<String>> _expanded = ValueNotifier<Set<String>>(<String>{});

  void _toggle(String id) {
    final Set<String> s = {..._expanded.value};
    s.contains(id) ? s.remove(id) : s.add(id);
    _expanded.value = s;
  }

  void _open(String id) => _expanded.value = {..._expanded.value, id};

  Future<void> _arenaSettings() async {
    final Map<String, dynamic> cur = await c.loadArenaSettings();
    if (!mounted) return;
    final Map<String, dynamic>? r = await ArenaSettingsDialog.show(context, cur);
    if (r == null) return;
    final List<AddonIssue> issues = await c.saveArenaSettings(r);
    if (!mounted) return;
    if (AddonValidator.hasErrors(issues)) {
      NotificationWidget(title: 'Gagal menyimpan', description: issues.where((e) => e.error).map((e) => e.message).join('\n')).error(context);
    } else {
      NotificationWidget(title: 'Tersimpan', description: 'Pengaturan Arena disimpan. Tekan "Terbitkan Versi" agar sampai ke siswa.').success(context);
    }
  }

  Future<void> _addChapter() async {
    final int n = c.chapters.length + 1;
    final ({String title, List<String> objectives})? r = await RoadmapChapterDialog.show(context, number: n);
    if (r == null) return;
    final String id = await c.saveChapter(title: r.title, objectives: r.objectives);
    _open(id);
  }

  Future<void> _editChapter(AddonModuleModel ch, int number) async {
    Map<String, dynamic> d = const {};
    try {
      d = await c.loadData(ch);
    } catch (_) {}
    if (!mounted) return;
    final List<String> obj = d['objectives'] is List ? [for (final dynamic x in d['objectives'] as List) '$x'] : const [];
    final ({String title, List<String> objectives})? r = await RoadmapChapterDialog.show(context, number: number, title: ch.title, objectives: obj, isNew: false);
    if (r != null) await c.saveChapter(existing: ch, title: r.title, objectives: r.objectives);
  }

  Future<void> _addMateri({AddonModuleModel? chapter, int number = 0}) async {
    if (!_isPackage) return _openEditor();
    final Map<String, dynamic>? tpl = await RoadmapStepPicker.show(
      context,
      existingIds: c.moduleIds,
      section: chapter == null ? '' : await c.lastSection(chapter.id),
      chapter: chapter?.id ?? '',
      chapterLabel: chapter == null ? '' : 'Bab $number',
    );
    if (tpl == null || !mounted) return;
    await pushGlobalScreen(
      widget: AddonModuleEditorPage(controller: c, initial: tpl),
    );
    if (chapter != null) _open(chapter.id);
  }

  Future<void> _previewChapter(AddonModuleModel ch, int number) async {
    try {
      final Map<String, dynamic> d = await c.loadData(ch);
      final List<Map<String, dynamic>> mods = <Map<String, dynamic>>[];
      for (final AddonModuleModel m in [...c.looseMateri, ...c.materiOf(ch.id)].where((m) => m.isActive)) {
        mods.add(await c.loadData(m));
      }
      if (!mounted) return;
      final List<String> obj = d['objectives'] is List ? [for (final dynamic x in d['objectives'] as List) '$x'] : const [];
      await RoadmapPreview.show(context, title: 'Bab $number · ${ch.title}', subtitle: c.addon.value.title ?? '', modules: mods, objectives: obj);
    } catch (e) {
      if (mounted) NotificationWidget(title: 'Error', description: 'Gagal memuat bab: $e').error(context);
    }
  }

  Future<void> _openEditor({AddonModuleModel? m}) async {
    Map<String, dynamic>? data;
    if (m != null) {
      try {
        data = await c.loadData(m);
      } catch (e) {
        if (mounted) NotificationWidget(title: 'Error', description: 'Gagal memuat materi: $e').error(context);
        return;
      }
    }
    await pushGlobalScreen(
      widget: AddonModuleEditorPage(controller: c, initial: data, originalId: m?.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      backgroundColor: AddonUi.bg,
      appBar: AppBar(
        backgroundColor: AddonUi.bg,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_line, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Obx(
          () => Text(
            'Materi · ${c.addon.value.title}',
            style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 12, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _summaryCard(isDesktop),
                    const SizedBox(height: 14),
                    _tabs(),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Obx(() {
                          final List<Widget Function()> tabs = c.addon.value.isBuiltin ? [_builtinTab, _modulesTab, _assetsTab, _releasesTab] : [_modulesTab, _assetsTab, _releasesTab];
                          return tabs[_tab.value.clamp(0, tabs.length - 1)]();
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // overlay proses
          Obx(
            () => c.isBusy.value
                ? Container(
                    color: Colors.black26,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(color: AddonUi.primary),
                            const SizedBox(height: 12),
                            Text(c.busyText.value, style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- ringkasan & tombol utama
  Widget _summaryCard(bool isDesktop) => Obx(() {
    final AddonModel a = c.addon.value;
    final AddonEngineSpec? e = c.engine;
    final Widget info = Row(
      children: [
        AddonUi.cover(a, width: 72, height: 45),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.title ?? '-',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (a.isChapter)
                    AddonUi.badge(text: 'PAKET MATERI', icon: Icons.route_rounded, bgColor: AddonUi.typeColor(AddonType.chapter).withOpacity(0.1), textColor: AddonUi.typeColor(AddonType.chapter))
                  else
                    AddonUi.badge(text: e?.name ?? '${a.engine}', icon: Remix.cpu_line, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
                  if (a.isChapter) AddonUi.badge(text: '${c.chapters.length} bab · ${c.modules.where((m) => !m.isChapter).length} materi', bgColor: Colors.grey.shade100, textColor: Colors.black87),
                  if (c.isArena) AddonUi.badge(text: '${c.arenaSetCount} set soal${c.arenaSettingsModule == null ? ' · pengaturan bawaan' : ''}', bgColor: Colors.grey.shade100, textColor: Colors.black87),
                  AddonUi.sourceBadge(a),
                  AddonUi.badge(text: a.packagePath == null ? 'belum pernah terbit' : 'terbit v${a.version} · ${AddonModel.formatSize(a.packageSize)}', bgColor: Colors.grey.shade100, textColor: Colors.black87),
                  if (a.pendingChanges) AddonUi.badge(text: 'ADA PERUBAHAN BELUM TERBIT', icon: Remix.error_warning_line, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                ],
              ),
              if (a.isRecipeLab) ...[
                const SizedBox(height: 6),
                Text('Lab Interaktif: setiap materi "lab_scene" = satu percobaan beranimasi. Gambar diunggah di tab Aset atau ikut di zip import. Siswa melihat percobaan dikelompokkan per "category".', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
              if (a.isBuiltin) ...[
                const SizedBox(height: 6),
                Text('Lab bawaan: ${c.builtinActiveCount} dari ${c.builtinItems.length} materi bawaan tampil di Skulhub. Materi tambahan (preset, model 3D, kuis) bersifat opsional.', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ],
          ),
        ),
      ],
    );
    final Widget buttons = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      children: [
        if (_isPackage)
          _btn('Tambah Bab', Remix.add_line, AddonUi.primary, _addChapter)
        else if (c.isArena) ...[
          _btn('Tambah Set Soal', Remix.add_line, AddonUi.primary, _addMateri),
          _btn('Pengaturan Arena', Icons.tune_rounded, AddonUi.typeColor(AddonType.arena), _arenaSettings),
        ] else
          _btn(a.isRecipeLab ? 'Tambah Percobaan' : 'Tambah Materi', Remix.add_line, AddonUi.primary, _addMateri),
        _btn('Import JSON / Zip', Remix.upload_2_line, const Color(0xFF5B8DEF), _import),
        _btn('Terbitkan Versi', Remix.rocket_2_line, AddonUi.green, _publishDialog),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: isDesktop
          ? Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 16),
                buttons,
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [info, const SizedBox(height: 12), buttons]),
    );
  });

  Widget _btn(String text, IconData icon, Color color, VoidCallback onTap) => SizedBox(
    height: 40,
    child: DynamicButton(
      onTap: onTap,
      backgroundColor: color,
      hoverColor: color.withOpacity(0.85),
      borderRadius: BorderRadius.circular(8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      builder: (h) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.white),
          ),
        ],
      ),
    ),
  );

  Widget _tabs() => Obx(() {
    Widget item(String label, int i, int count) {
      final bool sel = _tab.value == i;
      return InkWell(
        onTap: () => _tab.value = i,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? AddonUi.primary.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? AddonUi.primary.withOpacity(0.4) : Colors.grey.shade200),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(fontSize: 12.5, fontWeight: sel ? FontWeight.w700 : FontWeight.w500, color: sel ? AddonUi.primary : Colors.grey.shade600),
          ),
        ),
      );
    }

    final bool b = c.addon.value.isBuiltin;
    final int o = b ? 1 : 0;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (b) item('Materi Bawaan', 0, c.builtinActiveCount),
        item(b ? 'Materi Tambahan' : (_isPackage ? 'Bab & Materi' : 'Materi'), o, _isPackage ? c.chapters.length : c.modules.length),
        item('Aset', o + 1, c.assets.length),
        item('Riwayat Rilis', o + 2, c.releases.length),
      ],
    );
  });

  // --------------------------------------------------------------- tab materi bawaan (lab)
  Widget _builtinTab() {
    final AddonEngineSpec? e = c.engine;
    if (e == null || c.builtinItems.isEmpty)
      return Center(
        child: Text('Engine ini tidak memiliki materi bawaan.', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400)),
      );
    final List<String> cats = e.builtinCategories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AddonUi.tableHeader,
            borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
          ),
          child: Row(
            children: [
              const Icon(Icons.memory_rounded, size: 16, color: Color(0xFF2563EB)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Materi bawaan ${e.name}: ${c.builtinActiveCount} dari ${c.builtinItems.length} ditampilkan. Matikan untuk menyembunyikan dari siswa — berlaku langsung, tanpa terbit ulang.',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 6),
            children: [
              for (final String cat in cats) ...[
                Builder(
                  builder: (ctx) {
                    final List<AddonBuiltinItem> items = c.builtinItems.where((i) => i.category == cat).toList();
                    final int on = items.where((i) => c.isBuiltinActive(i.id)).length;
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 16,
                            decoration: BoxDecoration(color: AddonUi.subjectColor(e.subject), borderRadius: BorderRadius.circular(2)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$cat  ·  $on/${items.length}',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.black87),
                            ),
                          ),
                          Text('Semua', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                          Transform.scale(
                            scale: 0.75,
                            child: CupertinoSwitch(activeColor: AddonUi.primary, value: on == items.length, onChanged: (v) => c.toggleBuiltinCategory(cat, v)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                for (final AddonBuiltinItem i in c.builtinItems.where((i) => i.category == cat))
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: c.isBuiltinActive(i.id) ? Colors.white : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade100),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.play_circle_outline_rounded, size: 16, color: c.isBuiltinActive(i.id) ? AddonUi.subjectColor(e.subject) : Colors.grey.shade300),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            i.title,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.isBuiltinActive(i.id) ? Colors.black87 : Colors.grey.shade400),
                          ),
                        ),
                        Tooltip(
                          message: 'id untuk preset/e-course',
                          child: AddonUi.badge(text: i.id, bgColor: Colors.grey.shade100, textColor: Colors.black45),
                        ),
                        const SizedBox(width: 6),
                        Transform.scale(
                          scale: 0.75,
                          child: CupertinoSwitch(activeColor: AddonUi.primary, value: c.isBuiltinActive(i.id), onChanged: (v) => c.toggleBuiltin(i.id, v)),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- tab materi
  Widget _modulesTab() {
    if (c.isLoading.value) return const LoadingAnimationWidget();
    if (_isPackage) return _chaptersTab();
    if (c.modules.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Remix.stack_line, size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 10),
              Text(c.addon.value.isBuiltin ? 'Belum ada materi tambahan (opsional).' : 'Belum ada materi.', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
              const SizedBox(height: 4),
              Text(
                'Tekan "Tambah Materi" untuk mulai dari template, atau "Import" untuk mengunggah banyak sekaligus.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade400),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: AddonUi.tableHeader,
            borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
          ),
          child: Text('${c.modules.length} materi · ${c.activeCount} aktif · seret ⋮⋮ untuk mengurutkan', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: c.modules.length,
            onReorder: c.reorder,
            itemBuilder: (ctx, i) {
              final AddonModuleModel m = c.modules[i];
              final AddonModuleType? t = c.engine?.id == 'roadmap' ? AddonRoadmap.typeOf(m.type) : c.engine?.moduleType(m.type);
              return Container(
                key: ValueKey<String>(m.id),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.drag_indicator_rounded, color: Colors.grey.shade400),
                      ),
                    ),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade500),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.title,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: m.isActive ? Colors.black87 : Colors.grey.shade400),
                          ),
                          const SizedBox(height: 3),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              AddonUi.badge(text: t?.label ?? m.type, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
                              if ((m.summary ?? '').isNotEmpty) AddonUi.badge(text: m.summary!, bgColor: Colors.grey.shade100, textColor: Colors.black87),
                              AddonUi.badge(text: 'id: ${m.id}', bgColor: Colors.grey.shade100, textColor: Colors.black54),
                              AddonUi.badge(text: AddonModel.formatSize(m.size), bgColor: Colors.grey.shade100, textColor: Colors.black54),
                              if (m.dataPath != null) AddonUi.badge(text: 'disimpan di Storage', bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Tooltip(
                      message: m.isActive ? 'Aktif (ikut diterbitkan)' : 'Nonaktif (tidak ikut terbit)',
                      child: Transform.scale(
                        scale: 0.8,
                        child: CupertinoSwitch(activeColor: AddonUi.primary, value: m.isActive, onChanged: (v) => c.toggleModule(m, v)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AddonUi.actionButton(
                      tooltip: 'Edit JSON',
                      icon: Remix.edit_line,
                      bgColor: const Color(0xFFFFF0F0),
                      iconColor: AddonUi.primary,
                      onTap: () => _openEditor(m: m),
                    ),
                    const SizedBox(width: 8),
                    AddonUi.actionButton(
                      tooltip: 'Hapus',
                      icon: Remix.delete_bin_line,
                      bgColor: const Color(0xFFFFF0F0),
                      iconColor: Colors.red,
                      onTap: () => NotificationWidget(title: 'Hapus materi', description: 'Hapus "${m.title}"?').deleteAlert(context: context, onConfirm: () async => await c.deleteModule(m)),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------- tab bab & materi (Paket Materi)
  static String _kindOfType(String type) => switch (type) {
    'course_chapter' => 'read',
    'tutorial_guide' => 'tutorial',
    'lab_item' => 'lab',
    'flashcard_deck' => 'cards',
    'quiz_set' => 'quiz',
    'play_game' => 'game',
    'play_content' || 'play_skin' => 'support',
    _ => 'lab', // materi tambahan lab (preset, model 3D, …)
  };

  Widget _chaptersTab() {
    final List<AddonModuleModel> chs = c.chapters;
    final List<AddonModuleModel> loose = c.looseMateri;
    final int nMateri = c.modules.where((m) => !m.isChapter).length;
    if (chs.isEmpty && loose.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.route_rounded, size: 42, color: Colors.grey.shade300),
              const SizedBox(height: 10),
              Text(
                'Paket ini belum punya bab.',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 4),
              Text(
                'Tambah bab dulu, lalu isi setiap bab dengan materi (bacaan, lab, game, kuis…).\nAtau "Import JSON / Zip" untuk paket yang sudah jadi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade400, height: 1.4),
              ),
              const SizedBox(height: 14),
              _btn('Tambah Bab', Remix.add_line, AddonUi.primary, _addChapter),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          decoration: const BoxDecoration(
            color: AddonUi.tableHeader,
            borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text('${chs.length} bab · $nMateri materi · seret ⋮⋮ untuk mengurutkan (nomor bab ikut berubah)', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ),
              ValueListenableBuilder<Set<String>>(
                valueListenable: _expanded,
                builder: (_, open, __) {
                  final bool all = chs.isNotEmpty && chs.every((x) => open.contains(x.id));
                  return TextButton.icon(
                    onPressed: () => _expanded.value = all ? <String>{} : chs.map((x) => x.id).toSet(),
                    icon: Icon(all ? Icons.unfold_less_rounded : Icons.unfold_more_rounded, size: 16),
                    label: Text(all ? 'Tutup semua' : 'Buka semua', style: const TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                  );
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<Set<String>>(
            valueListenable: _expanded,
            builder: (_, open, __) => ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
              header: loose.isEmpty ? null : _looseSection(loose),
              footer: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: OutlinedButton.icon(
                  onPressed: _addChapter,
                  icon: const Icon(Remix.add_line, size: 16),
                  label: Text('Tambah Bab ${chs.length + 1}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AddonUi.primary,
                    side: BorderSide(color: AddonUi.primary.withOpacity(0.35)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              itemCount: chs.length,
              onReorder: c.reorderChapters,
              proxyDecorator: (child, _, __) => Material(color: Colors.transparent, elevation: 6, shadowColor: Colors.black26, borderRadius: BorderRadius.circular(12), child: child),
              itemBuilder: (_, i) => _chapterCard(chs[i], i, open.contains(chs[i].id), chs),
            ),
          ),
        ),
      ],
    );
  }

  Widget _chapterCard(AddonModuleModel ch, int i, bool open, List<AddonModuleModel> chs) {
    final int number = i + 1;
    final List<AddonModuleModel> items = c.materiOf(ch.id);
    final Color col = AddonUi.typeColor(AddonType.chapter);
    return Container(
      key: ValueKey<String>('ch_${ch.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: open ? col.withOpacity(0.35) : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _toggle(ch.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator_rounded, color: Colors.grey.shade400),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: ch.isActive ? col : Colors.grey.shade300, shape: BoxShape.circle),
                    child: Text(
                      '$number',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bab $number · ${ch.title}',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: ch.isActive ? Colors.black87 : Colors.grey.shade400),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            '${items.length} materi',
                            if (items.any((m) => !m.isActive)) '${items.where((m) => !m.isActive).length} nonaktif',
                            if ((ch.summary ?? '').isNotEmpty) ch.summary!,
                            if (!ch.isActive) 'bab nonaktif',
                          ].join(' · '),
                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  _iconBtn('Tambah materi', Remix.add_circle_line, AddonUi.primary, () => _addMateri(chapter: ch, number: number)),
                  _iconBtn('Pratinjau jalur', Icons.route_rounded, col, () => _previewChapter(ch, number)),
                  _iconBtn('Ubah judul & tujuan', Remix.edit_line, Colors.blueGrey, () => _editChapter(ch, number)),
                  Tooltip(
                    message: ch.isActive ? 'Bab aktif (ikut terbit)' : 'Bab nonaktif',
                    child: Transform.scale(
                      scale: 0.75,
                      child: CupertinoSwitch(activeColor: AddonUi.primary, value: ch.isActive, onChanged: (v) => c.toggleModule(ch, v)),
                    ),
                  ),
                  _iconBtn(
                    'Hapus bab',
                    Remix.delete_bin_line,
                    Colors.red,
                    () => NotificationWidget(title: 'Hapus bab', description: 'Hapus "Bab $number · ${ch.title}" beserta ${items.length} materi di dalamnya?').deleteAlert(context: context, onConfirm: () async => await c.deleteChapter(ch)),
                  ),
                  Icon(open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: Colors.grey.shade500),
                ],
              ),
            ),
          ),
          if (open) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(56, 14, 16, 6),
                child: Text('Belum ada materi di bab ini.', style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
              )
            else
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (o, n) => c.reorderInChapter(ch.id, o, n),
                proxyDecorator: (child, _, __) => Material(color: Colors.white, elevation: 4, shadowColor: Colors.black26, child: child),
                children: [for (int k = 0; k < items.length; k++) _materiRow(items[k], k, ch, chs)],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(52, 4, 12, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _addMateri(chapter: ch, number: number),
                  icon: const Icon(Remix.add_line, size: 16),
                  label: const Text('Tambah materi', style: TextStyle(fontSize: 12.5)),
                  style: TextButton.styleFrom(foregroundColor: AddonUi.primary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _materiRow(AddonModuleModel m, int k, AddonModuleModel? ch, List<AddonModuleModel> chs) {
    final String kind = _kindOfType(m.type);
    final Color kc = RoadmapStepStyle.color(kind);
    final AddonModuleType? t = AddonRoadmap.typeOf(m.type);
    return Container(
      key: ValueKey<String>('m_${m.id}'),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      child: Row(
        children: [
          if (ch != null)
            ReorderableDragStartListener(
              index: k,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(Icons.drag_indicator_rounded, size: 18, color: Colors.grey.shade400),
              ),
            )
          else
            const SizedBox(width: 30),
          SizedBox(
            width: 24,
            child: Text(
              ch == null ? '•' : '${k + 1}.',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade500),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: kc.withOpacity(m.isActive ? 0.12 : 0.05), borderRadius: BorderRadius.circular(8)),
            child: Icon(RoadmapStepStyle.icon(kind), size: 16, color: m.isActive ? kc : Colors.grey.shade400),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.title,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: m.isActive ? Colors.black87 : Colors.grey.shade400),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    AddonUi.badge(text: t?.label ?? m.type, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
                    if ((m.summary ?? '').isNotEmpty) AddonUi.badge(text: m.summary!, bgColor: Colors.grey.shade100, textColor: Colors.black87),
                    AddonUi.badge(text: 'id: ${m.id}', bgColor: Colors.grey.shade100, textColor: Colors.black54),
                  ],
                ),
              ],
            ),
          ),
          Tooltip(
            message: m.isActive ? 'Aktif (ikut diterbitkan)' : 'Nonaktif (tidak ikut terbit)',
            child: Transform.scale(
              scale: 0.75,
              child: CupertinoSwitch(activeColor: AddonUi.primary, value: m.isActive, onChanged: (v) => c.toggleModule(m, v)),
            ),
          ),
          _iconBtn('Edit materi', Remix.edit_line, AddonUi.primary, () => _openEditor(m: m)),
          if (_moveTargets(m, chs).isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'Pindahkan ke bab lain',
              color: Colors.white,
              surfaceTintColor: Colors.transparent,
              icon: Icon(Icons.drive_file_move_outline, size: 18, color: Colors.grey.shade600),
              onSelected: (id) => c.moveToChapter(m, id),
              itemBuilder: (_) => _moveTargets(m, chs),
            ),
          _iconBtn(
            'Hapus',
            Remix.delete_bin_line,
            Colors.red,
            () => NotificationWidget(title: 'Hapus materi', description: 'Hapus "${m.title}"?').deleteAlert(context: context, onConfirm: () async => await c.deleteModule(m)),
          ),
        ],
      ),
    );
  }

  List<PopupMenuEntry<String>> _moveTargets(AddonModuleModel m, List<AddonModuleModel> chs) => [
    for (int j = 0; j < chs.length; j++)
      if (chs[j].id != m.chapter)
        PopupMenuItem<String>(
          value: chs[j].id,
          child: Text('Pindah ke Bab ${j + 1} · ${chs[j].title}', style: const TextStyle(fontSize: 13)),
        ),
    if (m.chapter.isNotEmpty && (m.type == 'play_content' || m.type == 'play_skin'))
      const PopupMenuItem<String>(
        value: '',
        child: Text('Jadikan pendukung seluruh paket', style: TextStyle(fontSize: 13)),
      ),
  ];

  /// Materi tingkat paket: pendukung bersama (tampilan, bank umum) atau materi yang belum masuk bab.
  Widget _looseSection(List<AddonModuleModel> loose) {
    final bool hasSteps = loose.any((m) => m.type != 'play_content' && m.type != 'play_skin');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: hasSteps ? const Color(0xFFFCD34D) : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              hasSteps ? 'Belum masuk bab — pindahkan ke bab (ikon map) agar tampil di Skulhub' : 'Pendukung seluruh paket (tampilan / bank umum)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: hasSteps ? const Color(0xFFB45309) : Colors.grey.shade600),
            ),
          ),
          for (int k = 0; k < loose.length; k++) _materiRow(loose[k], k, null, c.chapters),
        ],
      ),
    );
  }

  Widget _iconBtn(String tip, IconData icon, Color color, VoidCallback onTap) => IconButton(
    tooltip: tip,
    visualDensity: VisualDensity.compact,
    icon: Icon(icon, size: 18, color: color),
    onPressed: onTap,
  );

  // --------------------------------------------------------------- tab aset
  Widget _assetsTab() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: AddonUi.tableHeader,
          borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text('Gambar, audio, GLB, GeoJSON. Rujuk di JSON dengan path, mis. "image": "assets/apple.png"', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ),
            TextButton.icon(
              onPressed: () async {
                try {
                  final String? p = await c.pickAndUploadAsset();
                  if (p != null && mounted) {
                    await Clipboard.setData(ClipboardData(text: p));
                    if (mounted) NotificationWidget(title: 'Aset terunggah', description: 'Path "$p" disalin — tempel di JSON materi.').success(context);
                  }
                } catch (e) {
                  if (mounted) NotificationWidget(title: 'Error', description: '$e').error(context);
                }
              },
              icon: const Icon(Remix.upload_cloud_2_line, size: 16),
              label: const Text('Upload aset', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
      Expanded(
        child: c.assets.isEmpty
            ? Center(
                child: Text('Belum ada aset. (Aset di dalam zip import juga otomatis masuk ke sini.)', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400)),
              )
            : ListView.separated(
                itemCount: c.assets.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (ctx, i) {
                  final AddonAssetModel a = c.assets[i];
                  final bool img = (a.contentType ?? '').startsWith('image/');
                  return ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                      child: img && a.url != null ? Image.network(a.url!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Remix.image_line)) : Icon(Remix.file_3_line, color: Colors.grey.shade500),
                    ),
                    title: SelectableText(a.path, style: const TextStyle(fontSize: 12.5, fontFamily: 'monospace')),
                    subtitle: Text('${a.contentType ?? '-'} · ${AddonModel.formatSize(a.size)}', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AddonUi.actionButton(
                          tooltip: 'Salin path',
                          icon: Remix.file_copy_line,
                          bgColor: const Color(0xFFF0F4FF),
                          iconColor: const Color(0xFF5B8DEF),
                          onTap: () => Clipboard.setData(ClipboardData(text: a.path)),
                        ),
                        const SizedBox(width: 8),
                        AddonUi.actionButton(
                          tooltip: 'Hapus',
                          icon: Remix.delete_bin_line,
                          bgColor: const Color(0xFFFFF0F0),
                          iconColor: Colors.red,
                          onTap: () => NotificationWidget(title: 'Hapus aset', description: 'Hapus "${a.path}"? Materi yang merujuknya akan kehilangan gambar.').deleteAlert(context: context, onConfirm: () async => await c.deleteAsset(a)),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    ],
  );

  // --------------------------------------------------------------- tab rilis
  Widget _releasesTab() => c.releases.isEmpty
      ? Center(
          child: Text('Belum ada rilis. Tekan "Terbitkan Versi".', style: TextStyle(fontSize: 12.5, color: Colors.grey.shade400)),
        )
      : ListView.separated(
          itemCount: c.releases.length,
          separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
          itemBuilder: (ctx, i) {
            final AddonReleaseModel r = c.releases[i];
            final bool current = r.version == c.addon.value.version;
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: current ? AddonUi.green.withOpacity(0.15) : Colors.grey.shade100,
                child: Icon(Remix.rocket_2_line, size: 18, color: current ? AddonUi.green : Colors.grey.shade500),
              ),
              title: Row(
                children: [
                  Text('v${r.version}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  if (current) ...[const SizedBox(width: 8), AddonUi.badge(text: 'AKTIF DI SKULHUB', bgColor: const Color(0xFFE8F8EF), textColor: AddonUi.green)],
                ],
              ),
              subtitle: Text(
                '${AddonUi.date(r.createdAt)} · ${r.moduleCount} materi · ${AddonModel.formatSize(r.packageSize)}${r.createdBy != null ? ' · ${r.createdBy}' : ''}${(r.changelog ?? '').isNotEmpty ? '\n${r.changelog}' : ''}',
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600, height: 1.4),
              ),
              isThreeLine: (r.changelog ?? '').isNotEmpty,
              trailing: AddonUi.actionButton(
                tooltip: 'Salin URL paket',
                icon: Remix.links_line,
                bgColor: const Color(0xFFF0F4FF),
                iconColor: const Color(0xFF5B8DEF),
                onTap: () async {
                  final String? u = await c.releaseUrl(r);
                  if (u != null) await Clipboard.setData(ClipboardData(text: u));
                },
              ),
            );
          },
        );

  // --------------------------------------------------------------- import
  Future<void> _import() async {
    final picked = await c.pickImportFile();
    if (picked == null || !mounted) return;
    AddonImportResult r;
    try {
      r = AddonImport.parse(picked.bytes);
    } catch (e) {
      NotificationWidget(title: 'File tidak bisa dibaca', description: '$e').error(context);
      return;
    }
    final String zipEngine = '${r.manifest?['engine'] ?? ''}'.trim();
    final String myEngine = c.addon.value.engine ?? '';
    final bool intoPackage = myEngine == 'roadmap' && zipEngine != 'roadmap';
    // Paket Materi: materi dari zip lab/engine lain belum punya "engine" → diisi dari manifest zip,
    // lalu jadi langkah bab (percobaan resep selesai lewat tombol "Tandai selesai").
    int adopted = 0;
    if (intoPackage) {
      for (final Map<String, dynamic> m in r.modules) {
        if ('${m['engine'] ?? ''}'.trim().isNotEmpty) continue;
        final String e = AddonRoadmap.stepEngines.contains(zipEngine) ? zipEngine : ('${m['type']}' == 'lab_scene' ? 'dynamic_lab' : '');
        if (e.isEmpty) continue;
        m['engine'] = e;
        if (AddonRoadmap.labEngines.contains(e) && m['mark'] == null) m['mark'] = 'button';
        adopted++;
      }
    }
    final Set<String> known = {...c.assetPaths, ...r.assets.keys};
    final List<AddonIssue> issues = AddonValidator.validateAll(myEngine, r.modules, knownAssets: known, existingIds: c.modules.map((m) => m.id).toSet())
      // pilihan bab di bawah menggantikan peringatan "belum masuk bab"
      ..removeWhere((i) => intoPackage && i.message.contains('belum masuk bab'));
    if (zipEngine.isNotEmpty && zipEngine != myEngine && !(intoPackage && adopted > 0)) {
      // zip dibuat untuk engine lain (mis. zip Lab Interaktif diimpor ke Lab Fisika)
      final AddonEngineSpec? ze = AddonEngines.of(zipEngine), me = AddonEngines.of(myEngine);
      issues.insert(0, AddonIssue('manifest.engine', 'zip ini dibuat untuk ${ze?.name ?? zipEngine}, sedangkan addon ini ${me?.name ?? myEngine} — materi yang jenisnya tidak cocok akan ditolak', error: false));
    }
    // bab tujuan untuk materi yang belum punya "chapter"
    final List<AddonModuleModel> chs = c.chapters;
    // selalu ditanyakan (juga saat paket belum punya bab → bab baru dibuat otomatis)
    const String newChapter = '__bab_baru__';
    final bool askChapter = intoPackage && r.modules.any((m) => AddonRoadmap.isStep(m) && '${m['chapter'] ?? ''}'.trim().isEmpty);
    final ValueNotifier<String> target = ValueNotifier<String>(chs.isNotEmpty ? chs.last.id : newChapter);
    final TextEditingController newTitle = TextEditingController(text: '${r.manifest?['title'] ?? ''}'.trim().isEmpty ? 'Percobaan' : '${r.manifest!['title']}'.trim());
    if (!mounted) return;
    final bool? go = await AddonImportDialog.show(
      context,
      fileName: picked.name,
      modules: r.modules,
      assetCount: r.assets.length,
      issues: issues,
      note: intoPackage && adopted > 0 ? '$adopted materi dari ${AddonEngines.of(zipEngine)?.name ?? (zipEngine.isEmpty ? 'zip ini' : zipEngine)} dimasukkan sebagai langkah bab.' : null,
      askChapter: askChapter,
      chapterOptions: [
        for (int i = 0; i < chs.length; i++) (chs[i].id, 'Bab ${i + 1} · ${chs[i].title}'),
        (newChapter, 'Bab baru (Bab ${chs.length + 1})'),
        ('', 'Belum ditentukan (tidak tampil)'),
      ],
      target: target,
      newTitle: newTitle,
      newChapterId: newChapter,
    );
    String chapter = askChapter ? target.value : '';
    final String chTitle = newTitle.text.trim().isEmpty ? 'Percobaan' : newTitle.text.trim();
    target.dispose();
    newTitle.dispose();
    if (go != true) return;
    if (chapter == newChapter) {
      // bab baru ikut tersimpan bersama materi import (urutannya sebelum materinya)
      chapter = c.uniqueId('bab_$chTitle');
      r.modules.insert(0, <String, dynamic>{'type': AddonRoadmap.chapterType, 'id': chapter, 'title': chTitle, 'objectives': <String>[]});
    }
    if (chapter.isNotEmpty) {
      for (final Map<String, dynamic> m in r.modules) {
        if (AddonRoadmap.isStep(m) && '${m['chapter'] ?? ''}'.trim().isEmpty) m['chapter'] = chapter;
      }
    }
    try {
      final int n = await c.confirmImport(r);
      if (mounted) NotificationWidget(title: 'Import selesai', description: '$n materi tersimpan. Tekan "Terbitkan Versi" agar sampai ke user.').success(context);
    } catch (e) {
      if (mounted) NotificationWidget(title: 'Error', description: 'Import gagal: $e').error(context);
    }
  }

  // --------------------------------------------------------------- terbitkan
  Future<void> _publishDialog() async {
    final ({List<Map<String, dynamic>> modules, List<AddonIssue> issues}) pre;
    try {
      pre = await c.collectForPublish();
    } catch (e) {
      if (mounted) NotificationWidget(title: 'Error', description: '$e').error(context);
      return;
    }
    if (!mounted) return;
    final AddonModel a = c.addon.value;
    final RxString kind = (a.packagePath == null ? 'major' : 'minor').obs;
    final TextEditingController log = TextEditingController();
    final RxBool alsoPublish = true.obs;
    final int errs = pre.issues.where((e) => e.error).length;
    String next(String k) => AddonModel.nextVersion(a.packagePath == null && a.isBuiltin ? null : a.version, k);
    final bool? go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Terbitkan versi baru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${pre.modules.length} materi aktif${c.assets.isNotEmpty ? ' · ${c.assets.length} aset' : ''} akan digabung menjadi satu paket. User Skulhub akan melihat tombol "Perbarui materi".', style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4)),
              const SizedBox(height: 12),
              if (a.packagePath != null)
                Obx(
                  () => Wrap(
                    spacing: 8,
                    children: [
                      for (final List<String> k in const [
                        ['patch', 'Perbaikan kecil'],
                        ['minor', 'Tambah materi'],
                        ['major', 'Perubahan besar'],
                      ])
                        ChoiceChip(
                          label: Text('${k[1]} → v${next(k[0])}', style: const TextStyle(fontSize: 11.5)),
                          selected: kind.value == k[0],
                          onSelected: (_) => kind.value = k[0],
                        ),
                    ],
                  ),
                )
              else
                Text('Rilis pertama: v${next('major')}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(
                controller: log,
                minLines: 2,
                maxLines: 5,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Catatan versi (tampil di tab "Versi" Skulhub), mis. "Tambah tema Animals & Food"',
                  hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AddonUi.primary,
                  value: alsoPublish.value,
                  onChanged: (v) => alsoPublish.value = v ?? true,
                  title: const Text('Sekaligus tampilkan addon di Explore (Publish)', style: TextStyle(fontSize: 12.5)),
                ),
              ),
              if (pre.issues.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  constraints: const BoxConstraints(maxHeight: 160),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(8),
                    children: [
                      for (final AddonIssue i in pre.issues)
                        Text(
                          i.toString(),
                          style: TextStyle(fontSize: 11.5, fontFamily: 'monospace', color: i.error ? Colors.redAccent : const Color(0xFFB45309)),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton.icon(
            onPressed: errs > 0 ? null : () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AddonUi.green, foregroundColor: Colors.white, elevation: 0),
            icon: const Icon(Remix.rocket_2_line, size: 16),
            label: Text(errs > 0 ? 'Perbaiki $errs kesalahan dulu' : 'Terbitkan'),
          ),
        ],
      ),
    );
    final String changelog = log.text.trim();
    log.dispose();
    if (go != true) return;
    final String? err = await c.publish(kind: a.packagePath == null ? 'major' : kind.value, changelog: changelog, alsoPublishAddon: alsoPublish.value);
    if (!mounted) return;
    if (err == null) {
      NotificationWidget(title: 'Terbit!', description: '${a.title} v${c.addon.value.version} sudah bisa diunduh di Skulhub.').success(context);
      _tab.value = c.addon.value.isBuiltin ? 3 : 2;
    } else {
      NotificationWidget(title: 'Gagal', description: err).error(context);
    }
  }
}
