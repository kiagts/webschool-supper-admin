// agency_list_page.dart
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/agency/agency_list_controller.dart';
import 'package:teraschool/model/agency/agency_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/ui/page/agency/agency_form_page.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

class AgencyListPage extends StatefulWidget {
  const AgencyListPage({super.key});

  @override
  State<AgencyListPage> createState() => _AgencyListPageState();
}

class _AgencyListPageState extends State<AgencyListPage> {
  late final AgencyListController controller;
  final TextEditingController _searchCtrl = TextEditingController();

  static const Color _bgScaffold = Color(0xFFF6F8FC);
  static const Color _surface = Colors.white;
  static const Color _surfaceSoft = Color(0xFFF3F5FA);
  static const Color _hairline = Color(0xFFF1F5F9);
  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkSubtle = Color(0xFF94A3B8);

  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _emerald = Color(0xFF10B981);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _rose = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    controller = Get.put(AgencyListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<AgencyListController>();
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
              decoration: BoxDecoration(color: _indigo.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.global_line, size: 16, color: _indigo),
            ),
            const SizedBox(width: 10),
            const Text(
              'Agency Management',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Kelola mitra agency dan jaringan sekolah binaan', style: TextStyle(fontSize: 11.5, color: _inkMuted)),
      ],
    );

    final addBtn = Material(
      color: _indigo,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: () async {
          await pushGlobalScreen(widget: const AgencyFormPage());
          controller.refreshData();
        },
        borderRadius: BorderRadius.circular(9),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Remix.add_line, size: 15, color: Colors.white),
              SizedBox(width: 6),
              Text(
                'Tambah Agency',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );

    if (isMobile) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 10), addBtn]);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [title, addBtn]);
  }

  Widget _buildKpiRibbon(bool isMobile, bool isTablet) {
    final nf = NumberFormat('#,###', 'id_ID');
    final cards = [
      _kpiCard('Total Agencies', nf.format(controller.totalAgencies.value), 'Mitra terdaftar', Remix.global_line, _indigo),
      _kpiCard('Total Schools', nf.format(controller.totalSchools.value), 'Sekolah dalam ekosistem', Remix.building_2_line, _emerald),
      _kpiCard('Baru Bulan Ini', '+${nf.format(controller.newThisMonth.value)}', 'Agency bergabung', Remix.sparkling_line, _amber),
      _kpiCard('Dengan Logo', nf.format(controller.withLogoCount.value), 'Dari ${controller.items.length} dimuat', Remix.image_line, _purple),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: isMobile ? 220 : 280,
                  height: 36,
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
                    decoration: InputDecoration(
                      hintText: 'Cari nama agency...',
                      hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
                      prefixIcon: const Icon(Remix.search_line, size: 15, color: _inkSubtle),
                      filled: true,
                      fillColor: _surfaceSoft,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                Text('${controller.items.length} dimuat', style: const TextStyle(fontSize: 11.5, color: _inkMuted)),
              ],
            ),
          ),
          const Divider(height: 1, color: _hairline),

          if (controller.firstLoading.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(child: LoadingAnimationWidget()),
            )
          else if (controller.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 52),
              child: Column(
                children: [
                  Icon(Remix.global_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Belum ada data agency', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
                ],
              ),
            )
          else
            Column(
              children: [
                if (!isMobile)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    color: _surfaceSoft.withOpacity(0.75),
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            'NAMA AGENCY',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'STATUS',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                          ),
                        ),
                        SizedBox(
                          width: 112,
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
                  itemBuilder: (_, i) => _buildRow(controller.items[i], i, isMobile),
                ),
              ],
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
                        onPressed: controller.clientPaginate,
                        icon: const Icon(Remix.arrow_down_s_line, size: 16),
                        label: const Text('Muat Lebih Banyak', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(AgencyModel agency, int index, bool isMobile) {
    final bool isRegistered = agency.registered ?? false;
    final Color statusColor = isRegistered ? _emerald : _amber;
    final String statusLabel = isRegistered ? 'REGISTERED' : 'PENDING';

    Widget statusBadge() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3),
      decoration: BoxDecoration(color: statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        statusLabel,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: statusColor),
      ),
    );

    return Container(
      color: index.isOdd ? _surfaceSoft.withOpacity(0.35) : Colors.transparent,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 18, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: (agency.image != null && agency.image!.isNotEmpty) ? CachedNetworkImage(imageUrl: agency.image!, width: 36, height: 36, fit: BoxFit.cover, errorWidget: (_, _, _) => _fallbackLogo()) : _fallbackLogo(),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agency.name ?? 'Unknown Agency',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                      ),
                      if (isMobile) ...[const SizedBox(height: 4), statusBadge()],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isMobile)
            Expanded(
              flex: 3,
              child: Align(alignment: Alignment.centerLeft, child: statusBadge()),
            ),
          SizedBox(
            width: 112,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _iconAction(Remix.edit_line, _indigo, () async {
                  await pushGlobalScreen(widget: AgencyFormPage(agency: agency));
                  controller.refreshData();
                }),
                const SizedBox(width: 6),
                _iconAction(Remix.delete_bin_line, _rose, () {
                  NotificationWidget(title: 'Delete Agency', description: 'Are you sure want to delete this agency?').deleteAlert(
                    context: context,
                    onConfirm: () async => await controller.deleteData(data: agency, context: context),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconAction(IconData icon, Color color, VoidCallback onTap) {
    return Material(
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
    );
  }

  Widget _fallbackLogo() => Container(
    width: 36,
    height: 36,
    color: _indigo.withOpacity(0.08),
    child: const Icon(Remix.global_line, size: 16, color: _indigo),
  );
}
