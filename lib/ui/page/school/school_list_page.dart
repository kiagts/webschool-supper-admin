// school_list_page.dart
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_list_controller.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/ui/page/school/school_form_page.dart';
import 'package:teraschool/ui/page/school/school_users_page.dart';
import 'package:teraschool/widget/institution_filter_bottom_sheet.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

class SchoolListPage extends StatefulWidget {
  const SchoolListPage({super.key});

  @override
  State<SchoolListPage> createState() => _SchoolListPageState();
}

class _SchoolListPageState extends State<SchoolListPage> {
  late final SchoolListController controller;
  final TextEditingController _searchCtrl = TextEditingController();
  String? _selectedAgencyName;

  static const Color _bgScaffold = Color(0xFFF6F8FC);
  static const Color _surface = Colors.white;
  static const Color _surfaceSoft = Color(0xFFF3F5FA);
  static const Color _hairline = Color(0xFFF1F5F9);
  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkSubtle = Color(0xFF94A3B8);

  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _emerald = Color(0xFF10B981);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _rose = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    controller = Get.put(SchoolListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<SchoolListController>();
    super.dispose();
  }

  BoxDecoration _softCard({double radius = 14}) => BoxDecoration(
    color: _surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.032), blurRadius: 16, offset: const Offset(0, 4))],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 860;
          final isTablet = constraints.maxWidth >= 860 && constraints.maxWidth < 1180;

          return Obx(
            () => RefreshIndicator(
              onRefresh: controller.refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 22, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isMobile),
                    const SizedBox(height: 14),
                    _buildKpiRibbon(isMobile, isTablet),
                    const SizedBox(height: 14),
                    _buildTableCard(isMobile),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: _emerald.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.building_2_line, size: 16, color: _emerald),
            ),
            const SizedBox(width: 10),
            const Text(
              'School Management',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Kelola seluruh sekolah terdaftar, domain, kode institusi & pengguna', style: TextStyle(fontSize: 11.5, color: _inkMuted)),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _actionBtn(
          icon: Remix.global_line,
          label: controller.selectedAgencyId.value != null ? (_selectedAgencyName ?? 'Agency Dipilih') : 'Filter Agency',
          isActive: controller.selectedAgencyId.value != null,
          onTap: _openAgencyFilterSheet,
        ),
        _actionBtn(
          icon: Remix.add_line,
          label: 'Tambah Sekolah',
          isPrimary: true,
          onTap: () async {
            await pushGlobalScreen(widget: const SchoolFormPage());
            controller.refreshData();
          },
        ),
      ],
    );

    if (isMobile) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 10), actions]);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [title, actions]);
  }

  Widget _actionBtn({required IconData icon, required String label, required VoidCallback onTap, bool isPrimary = false, bool isActive = false}) {
    final bg = isPrimary ? _indigo : (isActive ? _indigo.withOpacity(0.09) : _surface);
    final fg = isPrimary ? Colors.white : (isActive ? _indigo : _inkPrimary);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiRibbon(bool isMobile, bool isTablet) {
    final nf = NumberFormat('#,###', 'id_ID');
    final cards = [
      _kpiCard('Total Schools', nf.format(controller.totalSchools.value), 'Institusi terdaftar', Remix.building_2_line, _indigo),
      _kpiCard('Active Schools', nf.format(controller.activeSchools.value), 'Berstatus aktif', Remix.checkbox_circle_line, _emerald),
      _kpiCard('Total Agencies', nf.format(controller.totalAgencies.value), 'Mitra pengelola', Remix.global_line, _purple),
      _kpiCard('Baru Bulan Ini', '+${nf.format(controller.newThisMonth.value)}', 'Registrasi bulan berjalan', Remix.sparkling_line, _amber),
    ];

    if (isMobile || isTablet) {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: cards.map((c) => SizedBox(width: isMobile ? 168 : 220, child: c)).toList(),
      );
    }
    return Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[Expanded(child: cards[i]), if (i < cards.length - 1) const SizedBox(width: 12)],
      ],
    );
  }

  Widget _kpiCard(String label, String value, String sub, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: _softCard(radius: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _inkMuted),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: accent.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 14, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: _inkSubtle),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(bool isMobile) {
    return Container(
      decoration: _softCard(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 280,
                  height: 36,
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
                    decoration: InputDecoration(
                      hintText: 'Cari nama sekolah...',
                      hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
                      prefixIcon: const Icon(Remix.search_line, size: 15, color: _inkSubtle),
                      filled: true,
                      fillColor: _surfaceSoft,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller.selectedAgencyId.value != null)
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _selectedAgencyName = null);
                          controller.setAgencyFilter(null);
                        },
                        icon: const Icon(Remix.close_line, size: 14, color: _rose),
                        label: const Text('Reset Filter', style: TextStyle(fontSize: 11.5, color: _rose)),
                      ),
                    Text(
                      '${controller.items.length} dimuat',
                      style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _hairline),

          if (controller.firstLoading.value || (controller.isLoading.value && controller.items.isEmpty))
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(child: LoadingAnimationWidget()),
            )
          else if (controller.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 52),
              child: Column(
                children: [
                  Icon(Remix.building_2_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Belum ada data sekolah', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
                ],
              ),
            )
          else if (isMobile)
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
              itemBuilder: (_, i) => _buildMobileRow(controller.items[i]),
            )
          else
            LayoutBuilder(
              builder: (_, c) {
                final width = c.maxWidth > 920 ? c.maxWidth : 920.0;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          color: _surfaceSoft.withOpacity(0.75),
                          child: const Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Text(
                                  'SEKOLAH',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'DOMAIN & EMAIL',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'KODE',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'AGENCY',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: Text(
                                  'AKSI',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
                          itemBuilder: (_, i) => _buildDesktopRow(controller.items[i], i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          if (controller.hasMorePages.value && controller.items.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: _hairline)),
              ),
              child: Center(
                child: controller.isLoadingMore.value
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton.icon(
                        onPressed: controller.nextPage,
                        icon: const Icon(Remix.arrow_down_s_line, size: 16),
                        label: const Text('Muat Lebih Banyak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopRow(SchoolModel school, int index) {
    return Container(
      color: index.isOdd ? _surfaceSoft.withOpacity(0.35) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _schoolAvatar(school.logo),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    school.name ?? 'Unknown School',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  school.domain ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: _inkPrimary),
                ),
                Text(
                  school.email ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: _inkSubtle),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(6)),
                child: Text(
                  school.institutionCode ?? '-',
                  style: const TextStyle(fontSize: 11, fontFamily: 'Monospace', fontWeight: FontWeight.w500, color: _inkPrimary),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              controller.agencyNameFor(school),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: _inkMuted),
            ),
          ),
          SizedBox(
            width: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _rowIconBtn(Remix.group_line, _indigo, 'Users', () => pushGlobalScreen(widget: SchoolUsersPage(school: school))),
                const SizedBox(width: 6),
                _rowIconBtn(Remix.edit_line, _emerald, 'Edit', () async {
                  await pushGlobalScreen(widget: SchoolFormPage(school: school));
                  controller.refreshData();
                }),
                const SizedBox(width: 6),
                _rowIconBtn(Remix.delete_bin_line, _rose, 'Delete', () {
                  NotificationWidget(title: 'Delete School', description: 'Are you sure want to delete this school?').deleteAlert(
                    context: context,
                    onConfirm: () async => await controller.deleteData(data: school, context: context),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileRow(SchoolModel school) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _schoolAvatar(school.logo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  school.name ?? 'Unknown School',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
                ),
                Text(
                  '${school.domain ?? '-'} • ${controller.agencyNameFor(school)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: _inkMuted),
                ),
              ],
            ),
          ),
          _rowIconBtn(Remix.group_line, _indigo, 'Users', () => pushGlobalScreen(widget: SchoolUsersPage(school: school))),
          const SizedBox(width: 6),
          _rowIconBtn(Remix.edit_line, _emerald, 'Edit', () async {
            await pushGlobalScreen(widget: SchoolFormPage(school: school));
            controller.refreshData();
          }),
        ],
      ),
    );
  }

  Widget _rowIconBtn(IconData icon, Color color, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }

  Widget _schoolAvatar(String? logo) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: (logo != null && logo.isNotEmpty) ? CachedNetworkImage(imageUrl: logo, width: 36, height: 36, fit: BoxFit.cover, errorWidget: (_, _, _) => _fallbackLogo()) : _fallbackLogo(),
    );
  }

  Widget _fallbackLogo() => Container(
    width: 36,
    height: 36,
    color: _indigo.withOpacity(0.08),
    child: const Icon(Remix.building_4_line, size: 16, color: _indigo),
  );

  Future<void> _openAgencyFilterSheet() async {
    final result = await InstitutionFilterBottomSheet.show(
      context,
      initialAgencyId: controller.selectedAgencyId.value,
      initialAgencyName: _selectedAgencyName,
    );
    if (result != null) {
      setState(() => _selectedAgencyName = result.agencyName);
      controller.setAgencyFilter(result.agencyId);
    }
  }
}
