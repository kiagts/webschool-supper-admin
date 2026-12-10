import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/addon/addon_engines.dart';
import '../../../../model/marketplace/addon/addon_model.dart';
import '../controllers/addon_list_controller.dart';
import '../widgets/addon_ui.dart';
import '../widgets/addon_world_library_dialog.dart';
import 'addon_form_page.dart';
import 'addon_module_page.dart';

class AddonListPage extends StatefulWidget {
  const AddonListPage({super.key});

  @override
  State<AddonListPage> createState() => _AddonListPageState();
}

class _AddonListPageState extends State<AddonListPage> {
  late AddonListController controller;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = Get.put(AddonListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<AddonListController>();
    super.dispose();
  }

  Future<void> _openForm([AddonModel? a]) async {
    final String? msg = await AddonFormPage.show(context, addon: a);
    if (msg == null || !mounted) return;
    controller.refreshData();
    NotificationWidget(title: 'Berhasil', description: msg).success(context);
  }

  Future<void> _openModules(AddonModel a) async {
    await pushGlobalScreen(widget: AddonModulePage(addon: a));
    controller.refreshData();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 850;
    return Scaffold(
      backgroundColor: AddonUi.bg,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: isMobile ? _mobileHeader() : _desktopHeader()),
          const SizedBox(height: 14),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _forceFreeCard()),
          const SizedBox(height: 14),
          _builtinSection(),
          Expanded(
            child: Obx(() {
              if (controller.firstLoading.value) return const LoadingAnimationWidget();
              if (controller.filteredItems.isEmpty) {
                return Center(
                  child: Text('Belum ada addon. Tekan "New Addon" untuk membuat.', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                );
              }
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: isMobile ? _mobileList() : _desktopTable(),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- header
  Widget _desktopHeader() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lab & Game Addons',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 2),
          Text('Aktifkan lab bawaan, unggah materi JSON, atur akses Gratis / Premium', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
        ],
      ),
      Row(
        children: [
          _subjectFilter(),
          const SizedBox(width: 12),
          _searchField(width: 240),
          const SizedBox(width: 12),
          _libraryButton(),
          const SizedBox(width: 8),
          _addButton(),
        ],
      ),
    ],
  );

  Widget _mobileHeader() => Column(
    children: [
      Row(
        children: [
          Expanded(child: _searchField()),
          const SizedBox(width: 12),
          _libraryButton(iconOnly: true),
          const SizedBox(width: 8),
          _addButton(iconOnly: true),
        ],
      ),
      const SizedBox(height: 10),
      Align(alignment: Alignment.centerLeft, child: _subjectFilter()),
    ],
  );

  Widget _searchField({double? width}) => SizedBox(
    width: width,
    height: 40,
    child: TextField(
      controller: _searchCtrl,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        hintText: 'Cari addon…',
        hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
        prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
      ),
    ),
  );

  Widget _subjectFilter() => Obx(
    () => Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.subjectFilter.value,
          icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500, size: 18),
          style: const TextStyle(fontSize: 13, color: Colors.black87),
          items: [
            const DropdownMenuItem(value: 'all', child: Text('Semua addon')),
            const DropdownMenuItem(value: 'legacy', child: Text('Format lama (perlu dihapus)')),
            for (final String t in AddonType.all) DropdownMenuItem(value: 'type:$t', child: Text('Jenis: ${AddonType.label(t)}')),
            for (final String s in controller.subjects) DropdownMenuItem(value: s, child: Text('Mapel: ${AddonSubject.label(s)}')),
          ],
          onChanged: (v) => controller.subjectFilter.value = v ?? 'all',
        ),
      ),
    ),
  );

  Widget _addButton({bool iconOnly = false}) => SizedBox(
    height: 40,
    child: DynamicButton(
      onTap: () => _openForm(),
      backgroundColor: AddonUi.primary,
      hoverColor: AddonUi.primary.withOpacity(0.85),
      borderRadius: BorderRadius.circular(8),
      padding: EdgeInsets.symmetric(horizontal: iconOnly ? 14 : 16),
      builder: (isHovered) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Remix.add_line, size: 16, color: Colors.white),
          if (!iconOnly) ...[
            const SizedBox(width: 6),
            const Text(
              'New Addon',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ],
      ),
    ),
  );

  /// Pustaka 3D global: kit dunia & karakter untuk game 3D semua paket.
  Widget _libraryButton({bool iconOnly = false}) => Tooltip(
    message: 'Pustaka 3D: dunia & karakter untuk semua paket',
    child: SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () => AddonLibrary3DDialog.show(context),
        backgroundColor: const Color(0xFFEFEAFD),
        hoverColor: const Color(0xFFE4DCFB),
        borderRadius: BorderRadius.circular(8),
        padding: EdgeInsets.symmetric(horizontal: iconOnly ? 12 : 14),
        builder: (isHovered) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.view_in_ar_rounded, size: 17, color: Color(0xFF6A4FC9)),
            if (!iconOnly) ...[
              const SizedBox(width: 6),
              const Text(
                'Pustaka 3D',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF4B3A8F)),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _forceFreeCard() => Obx(() {
    final bool on = controller.forceFreeAll.value;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: on ? const Color(0xFFE8F8EF) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: on ? AddonUi.green.withOpacity(0.4) : Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: on ? Colors.white : AddonUi.bg, borderRadius: BorderRadius.circular(8)),
            child: Icon(Remix.gift_line, color: on ? AddonUi.green : Colors.grey.shade500, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gratiskan semua addon',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                Text(
                  on ? 'AKTIF — semua addon terbuka gratis untuk semua user, apa pun pengaturan per addon.' : 'Nonaktif — setiap addon mengikuti pengaturan aksesnya masing-masing.',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          CupertinoSwitch(activeColor: AddonUi.green, value: on, onChanged: controller.setForceFreeAll),
        ],
      ),
    );
  });

  // --------------------------------------------------------------- lab bawaan (kartu Aktifkan)
  Widget _builtinSection() => Obx(() {
    if (controller.firstLoading.value) return const SizedBox.shrink();
    final List<AddonEngineSpec> list = controller.pendingBuiltins;
    if (list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.memory_rounded, size: 16, color: Color(0xFF2563EB)),
              const SizedBox(width: 6),
              const Text(
                'Lab Bawaan Tersedia',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(width: 8),
              Text('— sudah ada di aplikasi Skulhub, cukup aktifkan tanpa upload materi', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 146,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) => _builtinCard(list[i]),
            ),
          ),
        ],
      ),
    );
  });

  Widget _builtinCard(AddonEngineSpec e) {
    final Color c = AddonUi.subjectColor(e.subject);
    return Container(
      width: 300,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                child: Icon(AddonUi.subjectIcon(e.subject), size: 18, color: c),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.defaultTitle ?? e.name,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87),
                    ),
                    Text(
                      AddonSubject.label(e.subject),
                      style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${e.builtinContents.length} materi bawaan · ${e.builtinCategories.length} bab',
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c),
          ),
          const SizedBox(height: 2),
          Expanded(
            child: Text(
              e.defaultSubtitle ?? e.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.35),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              height: 32,
              child: DynamicButton(
                onTap: () => _activateDialog(e),
                backgroundColor: AddonUi.primary,
                hoverColor: AddonUi.primary.withOpacity(0.85),
                borderRadius: BorderRadius.circular(8),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                builder: (h) => const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.toggle_line, size: 15, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Aktifkan',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _activateDialog(AddonEngineSpec e) async {
    final RxString access = AddonAccess.free.obs;
    final Rxn<Timestamp> until = Rxn<Timestamp>();
    final RxBool publish = true.obs;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Aktifkan ${e.defaultTitle ?? e.name}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        content: SizedBox(
          width: 440,
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.description, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4)),
                const SizedBox(height: 14),
                const Text('Akses', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(label: const Text('Gratis'), selected: access.value == AddonAccess.free, onSelected: (_) => access.value = AddonAccess.free),
                    ChoiceChip(label: const Text('Premium'), selected: access.value == AddonAccess.premium, onSelected: (_) => access.value = AddonAccess.premium),
                    ChoiceChip(
                      label: Text(access.value == AddonAccess.freeUntil && until.value != null ? 'Gratis s.d. ${AddonUi.date(until.value)}' : 'Gratis s.d. tanggal…'),
                      selected: access.value == AddonAccess.freeUntil,
                      onSelected: (_) async {
                        final Timestamp? t = await AddonAccessBadge.pickFreeUntil(ctx, until.value);
                        if (t != null) {
                          until.value = t;
                          access.value = AddonAccess.freeUntil;
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AddonUi.primary,
                  value: publish.value,
                  onChanged: (v) => publish.value = v ?? true,
                  title: const Text('Langsung tampilkan di Explore Skulhub', style: TextStyle(fontSize: 12.5)),
                ),
                Text('Judul, cover, dan deskripsi bisa diubah nanti lewat Edit. Akses bisa diganti kapan saja dari tabel.', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AddonUi.primary, foregroundColor: Colors.white, elevation: 0),
            child: const Text('Aktifkan'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.activateBuiltin(e, access: access.value, freeUntil: until.value, publish: publish.value);
  }

  // --------------------------------------------------------------- tabel desktop
  Widget _desktopTable() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AddonUi.tableHeader,
          borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
        ),
        child: Row(
          children: [
            _cell('Addon', flex: 3, header: true),
            _cell('Engine & Isi', flex: 3, header: true),
            _cell('Akses', flex: 2, header: true),
            _cell('Published', width: 90, header: true, align: Alignment.center),
            _cell('Actions', width: 120, header: true, align: Alignment.center),
          ],
        ),
      ),
      Expanded(
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: controller.filteredItems.length,
          separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
          itemBuilder: (ctx, i) => _desktopRow(controller.filteredItems[i]),
        ),
      ),
    ],
  );

  Widget _desktopRow(AddonModel a) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Row(
            children: [
              AddonUi.cover(a, width: 64, height: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.title ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${a.subjectLabel} · ${a.typeLabel} · ${a.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(flex: 3, child: _engineInfo(a)),
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.centerLeft, child: _access(a)),
        ),
        SizedBox(width: 90, child: Center(child: _publishSwitch(a))),
        SizedBox(width: 120, child: _actions(a)),
      ],
    ),
  );

  // --------------------------------------------------------------- list mobile
  Widget _mobileList() => ListView.separated(
    padding: EdgeInsets.zero,
    physics: const BouncingScrollPhysics(),
    itemCount: controller.filteredItems.length,
    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade100),
    itemBuilder: (ctx, i) {
      final AddonModel a = controller.filteredItems[i];
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AddonUi.cover(a, width: 80, height: 50),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title ?? '-',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text('${a.subjectLabel} · ${a.typeLabel}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      _engineInfo(a),
                      const SizedBox(height: 8),
                      _access(a),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      'Publish',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(height: 24, child: Transform.scale(scale: 0.8, child: _publishSwitch(a, scale: false))),
                  ],
                ),
                _actions(a),
              ],
            ),
          ],
        ),
      );
    },
  );

  // --------------------------------------------------------------- bagian sel
  Widget _engineInfo(AddonModel a) {
    final AddonEngineSpec? e = AddonEngines.of(a.engine);
    final int count = a.contentCount > 0 ? a.contentCount : (a.isBuiltin ? (e?.builtinContents.length ?? 0) : 0);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        AddonUi.typeBadge(a.type),
        if (a.isChapter)
          AddonUi.badge(
            text: a.chapterCount > 0 ? '${a.chapterCount} bab' : 'belum ada bab terbit',
            icon: Icons.route_rounded,
            bgColor: AddonUi.typeColor(AddonType.chapter).withOpacity(0.1),
            textColor: AddonUi.typeColor(AddonType.chapter),
          )
        else
          AddonUi.badge(text: e?.name ?? (a.engine ?? '-'), icon: Remix.cpu_line, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
        if (a.isLegacy) AddonUi.badge(text: 'FORMAT LAMA · HAPUS', icon: Remix.delete_bin_line, bgColor: const Color(0xFFFFF0F0), textColor: AddonUi.primary),
        AddonUi.sourceBadge(a),
        AddonUi.badge(text: '$count materi', bgColor: Colors.grey.shade100, textColor: Colors.black87),
        if ((a.version ?? '').isNotEmpty) AddonUi.badge(text: 'v${a.version}', bgColor: Colors.grey.shade100, textColor: Colors.black54),
        if (a.pendingChanges) AddonUi.badge(text: 'BELUM TERBIT', icon: Remix.error_warning_line, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
      ],
    );
  }

  Widget _access(AddonModel a) => Obx(
    () => AddonAccessBadge(
      addon: a,
      forceFreeAll: controller.forceFreeAll.value,
      onChanged: (acc, until) => controller.setAccess(a, acc, until),
    ),
  );

  Widget _publishSwitch(AddonModel a, {bool scale = true}) {
    final Widget sw = CupertinoSwitch(activeColor: AddonUi.primary, value: a.isPublished, onChanged: (v) => controller.togglePublishStatus(a, v));
    return scale ? Transform.scale(scale: 0.85, child: sw) : sw;
  }

  Widget _actions(AddonModel a) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    mainAxisSize: MainAxisSize.min,
    children: [
      AddonUi.actionButton(
        tooltip: a.isBuiltin ? 'Materi tambahan (opsional)' : 'Kelola materi',
        icon: Remix.stack_line,
        bgColor: const Color(0xFFF0FDF4),
        iconColor: const Color(0xFF16A34A),
        onTap: () => _openModules(a),
      ),
      const SizedBox(width: 8),
      AddonUi.actionButton(tooltip: 'Edit', icon: Remix.edit_line, bgColor: const Color(0xFFFFF0F0), iconColor: AddonUi.primary, onTap: () => _openForm(a)),
      const SizedBox(width: 8),
      AddonUi.actionButton(
        tooltip: 'Hapus',
        icon: Remix.delete_bin_line,
        bgColor: const Color(0xFFFFF0F0),
        iconColor: Colors.red,
        onTap: () => NotificationWidget(title: 'Hapus addon', description: 'Hapus "${a.title}" beserta semua materinya? User yang sudah memasang tidak bisa memperbarui lagi.').deleteAlert(
          context: context,
          onConfirm: () async => await controller.deleteData(data: a),
        ),
      ),
    ],
  );

  Widget _cell(String text, {int? flex, double? width, bool header = false, Alignment align = Alignment.centerLeft}) {
    final Widget t = Align(
      alignment: align,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: header ? FontWeight.w500 : FontWeight.normal, color: header ? Colors.grey.shade600 : Colors.black87),
      ),
    );
    if (width != null) return SizedBox(width: width, child: t);
    return Expanded(flex: flex ?? 1, child: t);
  }
}
