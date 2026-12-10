// dashboard_page.dart
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:teraschool/controller/dashboard/dashboard_controller.dart';
import 'package:teraschool/controller/navigation_controller.dart';
import 'package:teraschool/model/finance/global_transaction_model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/responsive_builder.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController controller;
  final NavigationController _navController = Get.find<NavigationController>();

  // Soft Modern Palette (No Harsh Borders)
  static const Color _bgScaffold = Color(0xFFF6F8FC);
  static const Color _surface = Colors.white;
  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkSubtle = Color(0xFF94A3B8);
  static const Color _hairline = Color(0xFFF1F5F9);

  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _emerald = Color(0xFF10B981);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _rose = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    controller = Get.put(DashboardController());
  }

  @override
  void dispose() {
    Get.delete<DashboardController>();
    super.dispose();
  }

  void _navigate(String url) {
    _navController.navigateTo(url: url, context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      body: ResponsiveBuilder(
        mobileBuilder: (_, _) => _buildBody(context, crossAxisCount: 4),
        tabletBuilder: (_, _) => _buildBody(context, crossAxisCount: 8),
        desktopBuilder: (_, _) => _buildBody(context, crossAxisCount: 12),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required int crossAxisCount}) {
    final bool isDesktop = crossAxisCount == 12;
    final bool isTablet = crossAxisCount == 8;

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 22 : 14, vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Compact Soft Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard Overview',
                      style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ringkasan operasional, langganan aktif, dan transaksi global',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400, color: _inkMuted),
                    ),
                  ],
                ),
                Obx(
                  () => Material(
                    color: _surface,
                    borderRadius: BorderRadius.circular(9),
                    child: InkWell(
                      onTap: controller.isLoading.value ? null : controller.refreshAll,
                      borderRadius: BorderRadius.circular(9),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            controller.isLoading.value
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.8))
                                : const Icon(Remix.refresh_line, size: 15, color: _inkMuted),
                            const SizedBox(width: 6),
                            const Text('Refresh', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Pending Bank Approval Soft Banner
            Obx(() {
              if (controller.pendingBankCount.value == 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Material(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _navigate(Url.globalTransactions),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(color: _amber.withOpacity(0.16), shape: BoxShape.circle),
                            child: const Icon(Remix.bank_line, color: Color(0xFFD97706), size: 16),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Ada ${controller.pendingBankCount.value} transaksi menunggu verifikasi / persetujuan pembayaran.',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFF92400E)),
                            ),
                          ),
                          const Text(
                            'Tinjau →',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFD97706)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            StaggeredGrid.count(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              children: [
                // 1. TOP KPI CARDS
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 3 : (isTablet ? 4 : 4),
                  child: Obx(
                    () => _buildStatCard(
                      'Total Users',
                      NumberFormat('#,###', 'id_ID').format(controller.userTotal.value),
                      Remix.user_3_line,
                      _indigo,
                      subtitle: '${NumberFormat('#,###', 'id_ID').format(controller.userActive.value)} aktif',
                      onTap: () => _navigate(Url.userManagement),
                    ),
                  ),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 3 : (isTablet ? 4 : 4),
                  child: Obx(
                    () => _buildStatCard(
                      'Active Schools',
                      '${controller.schoolActive.value} / ${controller.schoolTotal.value}',
                      Remix.building_2_line,
                      _emerald,
                      subtitle: '${controller.agencyTotal.value} agencies terdaftar',
                      onTap: () => _navigate(Url.school),
                    ),
                  ),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 3 : (isTablet ? 4 : 4),
                  child: Obx(
                    () => _buildStatCard(
                      'Active Subscriptions',
                      NumberFormat('#,###', 'id_ID').format(controller.activeSubscriptions.value),
                      Remix.vip_crown_2_line,
                      _purple,
                      subtitle: 'Pelanggan berbayar aktif',
                      onTap: () => _navigate(Url.userSubscriptions),
                    ),
                  ),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 3 : (isTablet ? 4 : 4),
                  child: Obx(
                    () => _buildStatCard(
                      'Total Revenue',
                      controller.formatRupiahCompact(controller.totalRevenue.value),
                      Remix.wallet_3_line,
                      _amber,
                      subtitle: 'Bulan ini: ${controller.formatRupiahCompact(controller.monthlyRevenue.value)}',
                      onTap: () => _navigate(Url.globalTransactions),
                    ),
                  ),
                ),

                // 2. MIDDLE ROW: Registrations & Recent Schools
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 8 : crossAxisCount,
                  child: Obx(() => _buildOverviewChart()),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 4 : crossAxisCount,
                  child: Obx(() => _buildRecentSchools(controller.recentSchools)),
                ),

                // 3. FINANCE ROW: 7-Day Revenue Trend & Recent Global Transactions
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 7 : crossAxisCount,
                  child: Obx(() => _buildRevenueChart()),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 5 : crossAxisCount,
                  child: Obx(() => _buildRecentTransactions(controller.recentTransactions)),
                ),

                // 4. BOTTOM ROW: User Status Donut & Users by Role Bar
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 5 : crossAxisCount,
                  child: Obx(() => _buildDonutChart(controller)),
                ),
                StaggeredGridTile.fit(
                  crossAxisCellCount: isDesktop ? 7 : crossAxisCount,
                  child: Obx(() => _buildBarChart()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SOFT MODERN CARD PRIMITIVES
  // ==========================================
  Widget _buildBaseCard({required Widget child, EdgeInsetsGeometry? padding, double? height}) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      height: height,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withOpacity(0.032),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color accent, {
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: _buildBaseCard(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: const TextStyle(color: _inkMuted, fontSize: 11, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _inkPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _inkSubtle, fontSize: 10.5)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewChart() {
    final List<_ChartPoint> userData = controller.weeklyRegistrations.entries.map((e) => _ChartPoint(e.key, e.value.toDouble())).toList();
    final List<_ChartPoint> schoolData = controller.weeklySchoolRegistrations.entries.map((e) => _ChartPoint(e.key, e.value.toDouble())).toList();

    return _buildBaseCard(
      height: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle('Registrations Overview (Last 7 Days)'),
          const SizedBox(height: 6),
          Expanded(
            child: SfCartesianChart(
              margin: EdgeInsets.zero,
              plotAreaBorderWidth: 0,
              trackballBehavior: TrackballBehavior(
                enable: true,
                activationMode: ActivationMode.singleTap,
                tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
              ),
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              legend: const Legend(
                isVisible: true,
                position: LegendPosition.top,
                iconHeight: 8,
                iconWidth: 8,
                textStyle: TextStyle(fontSize: 10.5, color: _inkMuted),
              ),
              primaryXAxis: const CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(color: _inkSubtle, fontSize: 10.5),
              ),
              primaryYAxis: const NumericAxis(
                minimum: 0,
                axisLine: AxisLine(width: 0),
                majorTickLines: MajorTickLines(size: 0),
                majorGridLines: MajorGridLines(color: _hairline, dashArray: [4, 4]),
                labelStyle: TextStyle(color: _inkSubtle, fontSize: 10.5),
              ),
              series: <CartesianSeries>[
                SplineAreaSeries<_ChartPoint, String>(
                  name: 'Users',
                  dataSource: userData.isEmpty ? [_ChartPoint('-', 0)] : userData,
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  borderColor: _indigo,
                  borderWidth: 2,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_indigo.withOpacity(0.18), _indigo.withOpacity(0.01)],
                  ),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5, height: 5, color: Colors.white, borderWidth: 1.5, borderColor: _indigo),
                ),
                SplineAreaSeries<_ChartPoint, String>(
                  name: 'Schools',
                  dataSource: schoolData.isEmpty ? [_ChartPoint('-', 0)] : schoolData,
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  borderColor: _emerald,
                  borderWidth: 2,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_emerald.withOpacity(0.16), _emerald.withOpacity(0.01)],
                  ),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5, height: 5, color: Colors.white, borderWidth: 1.5, borderColor: _emerald),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    final List<_ChartPoint> revData = controller.weeklyRevenue.entries.map((e) => _ChartPoint(e.key, e.value)).toList();

    return _buildBaseCard(
      height: 270,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTitle('Global Revenue Trend (7 Hari)'),
              InkWell(
                onTap: () => _navigate(Url.globalTransactions),
                child: const Text('Lihat Laporan →', style: TextStyle(fontSize: 11.5, color: _indigo, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SfCartesianChart(
              margin: EdgeInsets.zero,
              plotAreaBorderWidth: 0,
              trackballBehavior: TrackballBehavior(enable: true, activationMode: ActivationMode.singleTap),
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              primaryXAxis: const CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(color: _inkSubtle, fontSize: 10.5),
              ),
              primaryYAxis: NumericAxis(
                minimum: 0,
                axisLine: const AxisLine(width: 0),
                majorTickLines: const MajorTickLines(size: 0),
                majorGridLines: const MajorGridLines(color: _hairline, dashArray: [4, 4]),
                numberFormat: NumberFormat.compact(locale: 'id_ID'),
                labelStyle: const TextStyle(color: _inkSubtle, fontSize: 10.5),
              ),
              series: <CartesianSeries>[
                SplineAreaSeries<_ChartPoint, String>(
                  name: 'Revenue',
                  dataSource: revData.isEmpty ? [_ChartPoint('-', 0)] : revData,
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  borderColor: _amber,
                  borderWidth: 2,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_amber.withOpacity(0.2), _amber.withOpacity(0.01)],
                  ),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5, height: 5, color: Colors.white, borderWidth: 1.5, borderColor: _amber),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(List<GlobalTransactionModel> items) {
    return _buildBaseCard(
      height: 270,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTitle('Recent Transactions'),
              InkWell(
                onTap: () => _navigate(Url.globalTransactions),
                child: const Text('View all', style: TextStyle(fontSize: 11.5, color: _indigo, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Expanded(child: Center(child: Text('Belum ada transaksi', style: TextStyle(color: _inkSubtle, fontSize: 12))))
          else
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(color: _hairline, height: 12),
                itemBuilder: (context, i) {
                  final tx = items[i];
                  final Color statusColor = switch (tx.status) {
                    GlobalTransactionStatus.succeeded => _emerald,
                    GlobalTransactionStatus.pending => _amber,
                    GlobalTransactionStatus.failed || GlobalTransactionStatus.cancelled => _rose,
                    GlobalTransactionStatus.refunded => _purple,
                  };

                  return InkWell(
                    onTap: () => _navigate(Url.globalTransactions),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
                          child: Icon(tx.gateway.toLowerCase().contains('bank') ? Remix.bank_line : Remix.exchange_dollar_line, size: 15, color: statusColor),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tx.userName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary)),
                              Text('${tx.itemName} • ${tx.gateway}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, color: _inkMuted)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(controller.formatRupiahCompact(tx.amount), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()])),
                            Text(tx.status.name.toUpperCase(), style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: statusColor)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentSchools(List<SchoolModel> items) {
    return _buildBaseCard(
      height: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTitle('Recent Schools'),
              InkWell(
                onTap: () => _navigate(Url.school),
                child: const Text('View all', style: TextStyle(fontSize: 11.5, color: _indigo, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Expanded(child: Center(child: Text('No Data', style: TextStyle(color: _inkSubtle, fontSize: 12))))
          else
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (context, i) {
                  final s = items[i];
                  return Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: (s.logo != null && s.logo!.isNotEmpty)
                            ? CachedNetworkImage(
                                imageUrl: s.logo!,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => Container(width: 36, height: 36, color: _hairline),
                                errorWidget: (_, _, _) => _fallbackSchoolIcon(),
                              )
                            : _fallbackSchoolIcon(),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name ?? 'Unknown School', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12.5, color: _inkPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(s.domain ?? s.email ?? 'No domain', style: const TextStyle(fontSize: 10.5, color: _inkMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallbackSchoolIcon() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: _indigo.withOpacity(0.08), borderRadius: BorderRadius.circular(9)),
      child: const Icon(Remix.building_4_line, color: _indigo, size: 17),
    );
  }

  Widget _buildDonutChart(DashboardController c) {
    final List<_ChartPoint> data = [
      _ChartPoint('Active', c.userActive.value.toDouble(), _indigo),
      _ChartPoint('Inactive', c.userInactive.value.toDouble(), _emerald),
    ];

    return _buildBaseCard(
      height: 235,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle('User Status Overview'),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SfCircularChart(
                    margin: EdgeInsets.zero,
                    tooltipBehavior: TooltipBehavior(enable: true),
                    annotations: [
                      CircularChartAnnotation(
                        widget: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(c.userTotal.value.toString(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _inkPrimary)),
                            const Text('Total', style: TextStyle(fontSize: 10, color: _inkMuted)),
                          ],
                        ),
                      ),
                    ],
                    series: <CircularSeries>[
                      DoughnutSeries<_ChartPoint, String>(
                        dataSource: data,
                        xValueMapper: (d, _) => d.x,
                        yValueMapper: (d, _) => d.y,
                        pointColorMapper: (d, _) => d.color,
                        innerRadius: '68%',
                        radius: '88%',
                        explode: true,
                        explodeOffset: '5%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: data
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 7, color: e.color),
                                const SizedBox(width: 7),
                                Expanded(child: Text(e.x, style: const TextStyle(fontSize: 11, color: _inkMuted))),
                                Text(e.y.toInt().toString(), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: _inkPrimary)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    const List<Color> barColors = [_indigo, _purple, _emerald, _amber, Color(0xFF06B6D4)];
    int colorIndex = 0;

    final List<_ChartPoint> data = controller.usersByRole.entries.map((e) {
      final point = _ChartPoint(e.key, e.value.toDouble(), barColors[colorIndex % barColors.length]);
      colorIndex++;
      return point;
    }).toList();

    return _buildBaseCard(
      height: 235,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitle('Users by Role'),
          const SizedBox(height: 10),
          Expanded(
            child: SfCartesianChart(
              margin: EdgeInsets.zero,
              plotAreaBorderWidth: 0,
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              primaryXAxis: const CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(color: _inkMuted, fontSize: 10.5),
              ),
              primaryYAxis: const NumericAxis(
                minimum: 0,
                axisLine: AxisLine(width: 0),
                majorTickLines: MajorTickLines(size: 0),
                majorGridLines: MajorGridLines(color: _hairline, dashArray: [4, 4]),
                labelStyle: TextStyle(color: _inkSubtle, fontSize: 10.5),
              ),
              series: <CartesianSeries>[
                ColumnSeries<_ChartPoint, String>(
                  name: 'Users',
                  dataSource: data.isEmpty ? [_ChartPoint('-', 0, Colors.grey)] : data,
                  xValueMapper: (d, _) => d.x,
                  yValueMapper: (d, _) => d.y,
                  pointColorMapper: (d, _) => d.color,
                  width: 0.34,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPoint {
  final String x;
  final double y;
  final Color? color;
  _ChartPoint(this.x, this.y, [this.color]);
}
