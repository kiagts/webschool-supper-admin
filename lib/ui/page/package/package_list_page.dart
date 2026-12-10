// package_list_page.dart
import 'dart:ui';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/package/package_list_controller.dart';
import 'package:teraschool/model/package/package_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import 'package_form_page.dart';

class PackageListPage extends StatefulWidget {
  const PackageListPage({super.key});

  @override
  State<PackageListPage> createState() => _PackageListPageState();
}

class _PackageListPageState extends State<PackageListPage> {
  late final PackageListController controller;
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
    controller = Get.put(PackageListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<PackageListController>();
    super.dispose();
  }

  BoxDecoration _softCard({double radius = 14}) => BoxDecoration(
    color: _surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.032), blurRadius: 16, offset: const Offset(0, 4))],
  );

  String _formatRp(num value) => 'Rp ${NumberFormat('#,###', 'id_ID').format(value)}';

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
              decoration: BoxDecoration(color: _purple.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.ticket_line, size: 16, color: _purple),
            ),
            const SizedBox(width: 10),
            const Text(
              'Subscription Packages',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Kelola paket langganan, harga, diskon, dan masa aktif', style: TextStyle(fontSize: 11.5, color: _inkMuted)),
      ],
    );

    final addBtn = Material(
      color: _indigo,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: () async {
          await pushGlobalScreen(widget: const PackageFormPage());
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
                'Tambah Paket',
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
    final cards = [
      _kpiCard('Total Packages', '${controller.totalPackages.value}', 'Semua paket tersedia', Remix.ticket_line, _indigo),
      _kpiCard('Popular Plans', '${controller.popularPackages.value}', 'Ditandai unggulan', Remix.star_line, _amber),
      _kpiCard('Promo / Diskon', '${controller.discountedPackages.value}', 'Memiliki harga diskon', Remix.price_tag_3_line, _emerald),
      _kpiCard('Rata-rata Harga', _formatRp(controller.averagePrice.value), 'Harga efektif per paket', Remix.wallet_3_line, _purple),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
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
                      hintText: 'Cari nama paket...',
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
                    _pillToggle('Semua', !controller.onlyPopular.value, () => controller.togglePopularFilter(false)),
                    const SizedBox(width: 6),
                    _pillToggle('Popular', controller.onlyPopular.value, () => controller.togglePopularFilter(true)),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _hairline),

          if (controller.firstLoading.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(child: LoadingAnimationWidget()),
            )
          else if (controller.filteredItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 52),
              child: Column(
                children: [
                  Icon(Remix.ticket_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Belum ada paket', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
                ],
              ),
            )
          else if (isMobile)
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.filteredItems.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
              itemBuilder: (_, i) => _buildMobileRow(controller.filteredItems[i]),
            )
          else
            LayoutBuilder(
              builder: (_, c) {
                final width = c.maxWidth > 860 ? c.maxWidth : 860.0;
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
                                  'NAMA PAKET & DESKRIPSI',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'HARGA',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'DURASI',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'LABEL',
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
                          itemCount: controller.filteredItems.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
                          itemBuilder: (_, i) => _buildDesktopRow(controller.filteredItems[i], i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _pillToggle(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
        decoration: BoxDecoration(color: active ? _indigo.withOpacity(0.1) : _surfaceSoft, borderRadius: BorderRadius.circular(8)),
        child: Text(
          label,
          style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
        ),
      ),
    );
  }

  Widget _buildDesktopRow(PackageModel package, int index) {
    final hasDiscount = package.discountPrice > 0 && package.discountPrice < package.price;

    return Container(
      color: index.isOdd ? _surfaceSoft.withOpacity(0.35) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  package.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                ),
                if (package.description.isNotEmpty)
                  Text(
                    package.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _inkMuted),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatRp(hasDiscount ? package.discountPrice : package.price),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
                ),
                if (hasDiscount)
                  Text(
                    _formatRp(package.price),
                    style: const TextStyle(fontSize: 10.5, color: _inkSubtle, decoration: TextDecoration.lineThrough),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text('${package.durationDays} hari', style: const TextStyle(fontSize: 12, color: _inkMuted)),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: package.isPopular
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3),
                      decoration: BoxDecoration(color: _amber.withOpacity(0.14), borderRadius: BorderRadius.circular(20)),
                      child: const Text(
                        'POPULAR',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFFB45309)),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3),
                      decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(20)),
                      child: const Text(
                        'STANDARD',
                        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w500, color: _inkMuted),
                      ),
                    ),
            ),
          ),
          SizedBox(
            width: 112,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _iconAction(Remix.edit_line, _indigo, () async {
                  await pushGlobalScreen(widget: PackageFormPage(package: package));
                  controller.refreshData();
                }),
                const SizedBox(width: 6),
                _iconAction(Remix.delete_bin_line, _rose, () {
                  NotificationWidget(title: 'Delete Package', description: 'Are you sure want to delete this package?').deleteAlert(
                    context: context,
                    onConfirm: () async => await controller.deleteData(data: package, context: context),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileRow(PackageModel package) {
    final hasDiscount = package.discountPrice > 0 && package.discountPrice < package.price;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  package.name,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
                ),
                const SizedBox(height: 2),
                Text('${_formatRp(hasDiscount ? package.discountPrice : package.price)} • ${package.durationDays} hari', style: const TextStyle(fontSize: 11.5, color: _inkMuted)),
              ],
            ),
          ),
          _iconAction(Remix.edit_line, _indigo, () async {
            await pushGlobalScreen(widget: PackageFormPage(package: package));
            controller.refreshData();
          }),
          const SizedBox(width: 6),
          _iconAction(Remix.delete_bin_line, _rose, () {
            NotificationWidget(title: 'Delete Package', description: 'Are you sure want to delete this package?').deleteAlert(
              context: context,
              onConfirm: () async => await controller.deleteData(data: package, context: context),
            );
          }),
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
}
