// user_subscription_report_page.dart
import 'dart:ui';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/widget/institution_filter_bottom_sheet.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/user_subscription_report_controller.dart';

class UserSubscriptionReportPage extends StatefulWidget {
  const UserSubscriptionReportPage({super.key});

  @override
  State<UserSubscriptionReportPage> createState() => _UserSubscriptionReportPageState();
}

class _UserSubscriptionReportPageState extends State<UserSubscriptionReportPage> {
  late final UserSubscriptionReportController controller;
  final TextEditingController _searchCtrl = TextEditingController();

  String? _selectedAgencyName;
  String? _selectedSchoolName;

  // Soft Modern Palette (No Harsh Borders)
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
  static const Color _rose = Color(0xFFEF4444);
  static const Color _violet = Color(0xFF8B5CF6);
  static const Color _cyan = Color(0xFF06B6D4);

  static const List<Color> _chartPalette = [_indigo, _violet, _emerald, _amber, _cyan, _rose];

  @override
  void initState() {
    super.initState();
    controller = Get.put(UserSubscriptionReportController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<UserSubscriptionReportController>();
    super.dispose();
  }

  BoxDecoration _softCardDecoration({double radius = 14}) {
    return BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.032),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 860;
          final bool isTablet = constraints.maxWidth >= 860 && constraints.maxWidth < 1180;

          return Obx(
            () => RefreshIndicator(
              onRefresh: () => controller.fetchSubscriptions(resetPage: false),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 22, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopHeader(isMobile),
                    const SizedBox(height: 14),
                    _buildCompactKpiRibbon(isMobile, isTablet),
                    const SizedBox(height: 14),
                    if (controller.showCharts.value) ...[
                      _buildAnalyticsSection(isMobile),
                      const SizedBox(height: 14),
                    ],
                    _buildDataTableCard(isMobile),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // =========================================================================
  // 1. COMPACT MODERN HEADER
  // =========================================================================
  Widget _buildTopHeader(bool isMobile) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: _indigo.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.vip_crown_2_line, size: 16, color: _indigo),
            ),
            const SizedBox(width: 10),
            const Text(
              'User Subscriptions Report',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'Sumber langsung dari profil users • Monitoring tier, masa berlaku & resinkronisasi',
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400, color: _inkMuted),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _buildInstitutionFilterButton(),
        _compactActionBtn(
          icon: controller.showCharts.value ? Remix.bar_chart_2_fill : Remix.bar_chart_2_line,
          label: controller.showCharts.value ? 'Sembunyikan Grafik' : 'Tampilkan Grafik',
          isActive: controller.showCharts.value,
          onTap: () => controller.showCharts.toggle(),
        ),
        _compactActionBtn(
          icon: Remix.loop_left_line,
          label: controller.isResyncing.value ? (controller.resyncProgressText.value.isNotEmpty ? controller.resyncProgressText.value : 'Resyncing...') : (controller.totalNeedsResync.value > 0 ? 'Resync Expired (${controller.totalNeedsResync.value})' : 'Resync Expired'),
          isActive: controller.isResyncing.value || controller.totalNeedsResync.value > 0,
          onTap: controller.isResyncing.value ? () {} : _confirmResyncExpired,
        ),
        _compactActionBtn(
          icon: Remix.refresh_line,
          label: 'Refresh',
          isPrimary: true,
          onTap: () => controller.fetchSubscriptions(resetPage: false),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [titleBlock, const SizedBox(height: 10), actions],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [titleBlock, actions],
    );
  }

  Widget _compactActionBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
    bool isActive = false,
  }) {
    final bg = isPrimary ? _indigo : (isActive ? _indigo.withValues(alpha: 0.09) : _surface);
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

  Widget _buildInstitutionFilterButton() {
    final hasFilter = controller.selectedAgencyId.value != null || controller.selectedSchoolId.value != null;
    String label = 'Filter Sekolah / Agency';
    if (controller.selectedSchoolId.value != null) {
      label = _selectedSchoolName ?? controller.schoolsMap[controller.selectedSchoolId.value]?.name ?? 'Sekolah Dipilih';
    } else if (controller.selectedAgencyId.value != null) {
      label = _selectedAgencyName ?? controller.agenciesMap[controller.selectedAgencyId.value]?.name ?? 'Agency Dipilih';
    }

    return _compactActionBtn(
      icon: Remix.building_2_line,
      label: label,
      isActive: hasFilter,
      onTap: _openInstitutionBottomSheet,
    );
  }

  // =========================================================================
  // 2. COMPACT KPI RIBBON
  // =========================================================================
  Widget _buildCompactKpiRibbon(bool isMobile, bool isTablet) {
    final numFmt = NumberFormat('#,###', 'id_ID');
    final cards = [
      _kpiTile(
        label: 'Total Subscribers',
        value: numFmt.format(controller.totalSubscriptions.value),
        sub: '${controller.tierDistribution.length} tier tercatat',
        icon: Remix.vip_crown_2_line,
        accent: _indigo,
      ),
      _kpiTile(
        label: 'Active Rate',
        value: numFmt.format(controller.totalActive.value),
        sub: '${controller.activeRatePercent.value.toStringAsFixed(1)}% dari total',
        icon: Remix.checkbox_circle_line,
        accent: _emerald,
      ),
      _kpiTile(
        label: 'Expiring ≤ 7 Hari',
        value: numFmt.format(controller.totalExpiringSoon.value),
        sub: 'Perlu follow-up',
        icon: Remix.alarm_warning_line,
        accent: _amber,
      ),
      _kpiTile(
        label: 'Perlu Resync',
        value: numFmt.format(controller.totalNeedsResync.value),
        sub: 'Tier aktif lewat tanggal',
        icon: Remix.loop_left_line,
        accent: _violet,
      ),
      _kpiTile(
        label: 'Expired / Free',
        value: numFmt.format(controller.totalExpired.value),
        sub: 'Masa berlaku habis',
        icon: Remix.close_circle_line,
        accent: _rose,
      ),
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
        for (int i = 0; i < cards.length; i++) ...[
          Expanded(child: cards[i]),
          if (i < cards.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _kpiTile({
    required String label,
    required String value,
    required String sub,
    required IconData icon,
    required Color accent,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: _softCardDecoration(radius: 13),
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
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 14, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _inkPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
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

  // =========================================================================
  // 3. INTERACTIVE BIG DATA CHARTS
  // =========================================================================
  Widget _buildAnalyticsSection(bool isMobile) {
    final growthCard = _buildGrowthChartCard();
    final breakdownCard = _buildBreakdownChartCard();

    if (isMobile) {
      return Column(children: [growthCard, const SizedBox(height: 12), breakdownCard]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: growthCard),
        const SizedBox(width: 12),
        Expanded(flex: 5, child: breakdownCard),
      ],
    );
  }

  Widget _buildGrowthChartCard() {
    final data = controller.trendSeries;

    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: _softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subscription Growth Trend (6 Bulan)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const Text('Tap / hover titik grafik untuk detail', style: TextStyle(fontSize: 10.5, color: _inkSubtle)),
          const SizedBox(height: 6),
          Expanded(
            child: SfCartesianChart(
              margin: EdgeInsets.zero,
              plotAreaBorderWidth: 0,
              legend: const Legend(
                isVisible: true,
                position: LegendPosition.top,
                iconHeight: 8,
                iconWidth: 8,
                textStyle: TextStyle(fontSize: 10.5, color: _inkMuted),
              ),
              trackballBehavior: TrackballBehavior(
                enable: true,
                activationMode: ActivationMode.singleTap,
                tooltipDisplayMode: TrackballDisplayMode.groupAllPoints,
                lineColor: _indigo.withValues(alpha: 0.28),
              ),
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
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
                SplineAreaSeries<SubTrendPoint, String>(
                  name: 'Total Tercatat',
                  dataSource: data.isEmpty ? [SubTrendPoint('-', 0, 0)] : data,
                  xValueMapper: (d, _) => d.label,
                  yValueMapper: (d, _) => d.totalCount,
                  borderColor: _indigo,
                  borderWidth: 2,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_indigo.withValues(alpha: 0.2), _indigo.withValues(alpha: 0.01)]),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5.5, height: 5.5, color: Colors.white, borderWidth: 1.6, borderColor: _indigo),
                ),
                SplineAreaSeries<SubTrendPoint, String>(
                  name: 'Masih Aktif',
                  dataSource: data.isEmpty ? [SubTrendPoint('-', 0, 0)] : data,
                  xValueMapper: (d, _) => d.label,
                  yValueMapper: (d, _) => d.activeCount,
                  borderColor: _emerald,
                  borderWidth: 2,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_emerald.withValues(alpha: 0.16), _emerald.withValues(alpha: 0.01)]),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5, height: 5, color: Colors.white, borderWidth: 1.5, borderColor: _emerald),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownChartCard() {
    final tab = controller.rightChartTab.value;

    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: _softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tab == 0 ? 'Distribusi Tier' : 'Top 5 Sekolah',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniTab('Tier', tab == 0, () => controller.rightChartTab.value = 0),
                    _miniTab('Sekolah', tab == 1, () => controller.rightChartTab.value = 1),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(child: tab == 0 ? _buildTierDonut() : _buildTopSchoolsBar()),
        ],
      ),
    );
  }

  Widget _miniTab(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: active ? _surface : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Text(
          label,
          style: TextStyle(fontSize: 10.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
        ),
      ),
    );
  }

  Widget _buildTierDonut() {
    final data = controller.tierDistribution;
    if (data.isEmpty)
      return const Center(
        child: Text('Belum ada data', style: TextStyle(fontSize: 12, color: _inkSubtle)),
      );
    return SfCircularChart(
      margin: EdgeInsets.zero,
      tooltipBehavior: TooltipBehavior(enable: true),
      legend: const Legend(
        isVisible: true,
        position: LegendPosition.right,
        overflowMode: LegendItemOverflowMode.wrap,
        textStyle: TextStyle(fontSize: 11, color: _inkPrimary),
      ),
      annotations: [
        CircularChartAnnotation(
          widget: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${controller.totalSubscriptions.value}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _inkPrimary),
              ),
              const Text('Total', style: TextStyle(fontSize: 10, color: _inkMuted)),
            ],
          ),
        ),
      ],
      series: <CircularSeries>[
        DoughnutSeries<SubMetricPoint, String>(
          dataSource: data,
          xValueMapper: (d, _) => d.label,
          yValueMapper: (d, _) => d.value,
          pointColorMapper: (_, i) => _chartPalette[i % _chartPalette.length],
          innerRadius: '65%',
          radius: '88%',
          explode: true,
          explodeOffset: '5%',
        ),
      ],
    );
  }

  Widget _buildTopSchoolsBar() {
    final data = controller.topSchoolsSeries;
    if (data.isEmpty)
      return const Center(
        child: Text('Belum ada data', style: TextStyle(fontSize: 12, color: _inkSubtle)),
      );
    return SfCartesianChart(
      margin: EdgeInsets.zero,
      plotAreaBorderWidth: 0,
      tooltipBehavior: TooltipBehavior(enable: true, header: ''),
      primaryXAxis: const CategoryAxis(
        majorGridLines: MajorGridLines(width: 0),
        axisLine: AxisLine(width: 0),
        maximumLabelWidth: 110,
        labelStyle: TextStyle(color: _inkPrimary, fontSize: 10.5),
      ),
      primaryYAxis: const NumericAxis(
        minimum: 0,
        axisLine: AxisLine(width: 0),
        majorTickLines: MajorTickLines(size: 0),
        majorGridLines: MajorGridLines(color: _hairline, dashArray: [3, 3]),
        labelStyle: TextStyle(color: _inkSubtle, fontSize: 10),
      ),
      series: <CartesianSeries>[
        BarSeries<SubMetricPoint, String>(
          name: 'Subscribers',
          dataSource: data,
          xValueMapper: (d, _) => d.label,
          yValueMapper: (d, _) => d.value,
          pointColorMapper: (_, i) => _chartPalette[i % _chartPalette.length],
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
          width: 0.52,
          dataLabelSettings: const DataLabelSettings(isVisible: true, textStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  // =========================================================================
  // 4. COMPACT BORDERLESS DATA TABLE
  // =========================================================================
  Widget _buildDataTableCard(bool isMobile) {
    return Container(
      decoration: _softCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.all(14), child: _buildTableToolbar(isMobile)),
          const Divider(height: 1, color: _hairline),

          if (controller.isLoadingPage.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(child: LoadingAnimationWidget()),
            )
          else if (controller.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 52),
              child: Column(
                children: [
                  Icon(Remix.vip_crown_2_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Tidak ada data subscription ditemukan', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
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
              builder: (context, tableConstraints) {
                const double minTableWidth = 1000;
                final double width = tableConstraints.maxWidth > minTableWidth ? tableConstraints.maxWidth : minTableWidth;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        _buildDesktopTableHeader(),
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

          _buildPaginationBar(),
        ],
      ),
    );
  }

  Widget _buildTableToolbar(bool isMobile) {
    final searchField = SizedBox(
      width: isMobile ? double.infinity : 260,
      height: 36,
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
        decoration: InputDecoration(
          hintText: 'Cari nama user, email, paket...',
          hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
          prefixIcon: const Icon(Remix.search_line, size: 15, color: _inkSubtle),
          filled: true,
          fillColor: _surfaceSoft,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
        ),
      ),
    );

    final chips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _statusPill('Semua', null),
          _statusPill('Aktif', UserSubFilterStatus.active),
          _statusPill('Expiring ≤7 Hr', UserSubFilterStatus.expiringSoon),
          _statusPill('Perlu Resync', UserSubFilterStatus.needsSync),
          _statusPill('Expired / Free', UserSubFilterStatus.expired),
          if (controller.selectedAgencyId.value != null || controller.selectedSchoolId.value != null || controller.selectedStatus.value != null || controller.selectedTier.value != null || controller.searchQuery.value.isNotEmpty)
            TextButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                setState(() {
                  _selectedAgencyName = null;
                  _selectedSchoolName = null;
                });
                controller.clearAllFilters();
              },
              icon: const Icon(Remix.close_line, size: 13, color: _rose),
              label: const Text(
                'Reset',
                style: TextStyle(fontSize: 11.5, color: _rose, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );

    if (isMobile) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [searchField, const SizedBox(height: 10), chips]);
    }

    return Row(
      children: [
        searchField,
        const SizedBox(width: 12),
        Expanded(child: chips),
        const SizedBox(width: 8),
        Text(
          '${controller.totalFilteredCount.value} data',
          style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }

  Widget _statusPill(String label, UserSubFilterStatus? status) {
    final active = controller.selectedStatus.value == status;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => controller.setStatusFilter(status),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(
            color: active ? _indigo.withValues(alpha: 0.1) : _surfaceSoft,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      color: _surfaceSoft.withValues(alpha: 0.75),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'SUBSCRIBER',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'SEKOLAH / AGENCY',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'PAKET & TIER',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'MASA BERLAKU',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 2,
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
    );
  }

  Widget _buildDesktopRow(UserModel user, int index) {
    final school = controller.schoolFor(user);
    final agency = controller.agencyFor(user);
    final df = DateFormat('dd MMM yyyy');
    final endTs = user.subscriptionEndDate;
    final daysLeft = endTs != null ? endTs.toDate().difference(DateTime.now()).inDays : null;
    final pkgName = (user.subscriptionDetails?.packageName.isNotEmpty ?? false) ? user.subscriptionDetails!.packageName : 'Tier ${user.subscriptionTier.toUpperCase()}';

    return InkWell(
      onTap: () => _showSubscriptionDetailDialog(user),
      hoverColor: _indigo.withValues(alpha: 0.025),
      child: Container(
        color: index.isOdd ? _surfaceSoft.withValues(alpha: 0.35) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: _indigo.withValues(alpha: 0.1),
                    backgroundImage: (user.image != null && user.image!.isNotEmpty) ? NetworkImage(user.image!) : null,
                    child: (user.image == null || user.image!.isEmpty)
                        ? Text(
                            ((user.name?.isNotEmpty ?? false) ? user.name![0] : 'U').toUpperCase(),
                            style: const TextStyle(color: _indigo, fontWeight: FontWeight.w600, fontSize: 11.5),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name ?? 'Unknown User',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                        ),
                        Text(
                          user.email ?? user.phone ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: _inkMuted),
                        ),
                      ],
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
                    school?.name ?? (user.schoolId != null ? 'School: ${user.schoolId}' : 'Global / Personal'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
                  ),
                  Text(
                    agency?.name ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: _inkSubtle),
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
                    pkgName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
                  ),
                  const SizedBox(height: 3),
                  _buildTierBadge(user.subscriptionTier),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    endTs != null ? df.format(endTs.toDate()) : 'Tanpa batas / -',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                  if (daysLeft != null)
                    Text(
                      daysLeft >= 0 ? 'Sisa $daysLeft hari' : 'Lewat ${daysLeft.abs()} hari',
                      style: TextStyle(fontSize: 10.5, color: daysLeft < 0 ? _rose : (daysLeft <= 7 ? _amber : _emerald)),
                    )
                  else
                    const Text('-', style: TextStyle(fontSize: 10.5, color: _inkSubtle)),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(user),
                  const SizedBox(height: 2),
                  Text(
                    (user.role ?? 'user').capitalizeFirst ?? 'User',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: _inkSubtle),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 112,
              child: Align(
                alignment: Alignment.centerRight,
                child: Material(
                  color: _indigo.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () => _showSubscriptionDetailDialog(user),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8.5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Remix.settings_3_line, size: 14, color: _indigo),
                          SizedBox(width: 5),
                          Text(
                            'Kelola',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _indigo),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileRow(UserModel user) {
    final school = controller.schoolFor(user);
    final df = DateFormat('dd MMM yyyy');
    final endTs = user.subscriptionEndDate;
    final pkgName = (user.subscriptionDetails?.packageName.isNotEmpty ?? false) ? user.subscriptionDetails!.packageName : 'Tier ${user.subscriptionTier.toUpperCase()}';

    return InkWell(
      onTap: () => _showSubscriptionDetailDialog(user),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    user.name ?? user.id ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
                  ),
                ),
                _buildStatusBadge(user),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${user.email ?? user.phone ?? '-'} • ${school?.name ?? 'Global'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: _inkMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildTierBadge(user.subscriptionTier),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$pkgName • ${endTs != null ? 's/d ${df.format(endTs.toDate())}' : '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: _inkMuted),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: _indigo.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: () => _showSubscriptionDetailDialog(user),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      child: Text(
                        'Kelola',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: _indigo),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTierBadge(String tier) {
    final lower = tier.toLowerCase();
    final Color color = lower == 'free' ? _inkMuted : (lower == 'ultra' || lower == 'pro' ? _violet : _indigo);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(
        tier.toUpperCase(),
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildStatusBadge(UserModel user) {
    final status = controller.effectiveStatusOf(user);
    final (Color color, String label) = switch (status) {
      UserSubFilterStatus.active => (_emerald, 'ACTIVE'),
      UserSubFilterStatus.expiringSoon => (_amber, 'EXPIRING'),
      UserSubFilterStatus.needsSync => (_violet, 'PERLU RESYNC'),
      UserSubFilterStatus.expired => (_rose, 'EXPIRED'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildPaginationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _hairline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Halaman ${controller.currentPage.value} dari ${controller.totalPages.value} (${controller.totalFilteredCount.value} data)',
            style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          Row(
            children: [
              IconButton(
                onPressed: controller.currentPage.value > 1 ? () => controller.goToPage(controller.currentPage.value - 1) : null,
                icon: const Icon(Remix.arrow_left_s_line, size: 18),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: controller.currentPage.value < controller.totalPages.value ? () => controller.goToPage(controller.currentPage.value + 1) : null,
                icon: const Icon(Remix.arrow_right_s_line, size: 18),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // 5. SERVER-SIDE BOTTOMSHEET & DETAIL MODAL
  // =========================================================================
  void _confirmResyncExpired() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: _surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: _indigo.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)),
                      child: const Icon(Remix.loop_left_line, size: 16, color: _indigo),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Resinkronisasi Akun Expired',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Proses ini akan memindai seluruh akun di koleksi users yang masih bertier non-free namun tanggal berakhirnya sudah lewat, lalu menurunkannya ke tier FREE secara atomik via Firestore Transaction. Lanjutkan?',
                  style: TextStyle(fontSize: 12.5, color: _inkMuted, height: 1.5),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: _inkMuted,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      ),
                      child: const Text('Batal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        controller.resyncExpiredSubscriptions();
                      },
                      icon: const Icon(Remix.checkbox_circle_line, size: 14.5),
                      label: const Text('Jalankan Resync', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _indigo,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openInstitutionBottomSheet() async {
    final result = await InstitutionFilterBottomSheet.show(
      context,
      initialAgencyId: controller.selectedAgencyId.value,
      initialAgencyName: _selectedAgencyName,
      initialSchoolId: controller.selectedSchoolId.value,
      initialSchoolName: _selectedSchoolName,
    );

    if (result != null) {
      setState(() {
        _selectedAgencyName = result.agencyName;
        _selectedSchoolName = result.schoolName;
      });
      controller.applyInstitutionFilter(agencyId: result.agencyId, schoolId: result.schoolId);
    }
  }

  void _showSubscriptionDetailDialog(UserModel user) {
    final school = controller.schoolFor(user);
    final agency = controller.agencyFor(user);
    final df = DateFormat('dd MMM yyyy, HH:mm');
    final noteCtrl = TextEditingController();
    int selectedDays = 30;
    final bool hasPaidAccess = controller.isPaidTier(user);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          backgroundColor: _surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Detail Langganan User',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                      ),
                      _buildStatusBadge(user),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _surfaceSoft.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Column(
                      children: [
                        _detailRow('User', '${user.name ?? '-'} (${user.email ?? user.phone ?? '-'})'),
                        _detailRow('Sekolah', school?.name ?? 'Global / Personal'),
                        _detailRow('Agency', agency?.name ?? '-'),
                        _detailRow('Tier & Paket', '${user.subscriptionTier.toUpperCase()} • ${user.subscriptionDetails?.packageName ?? '-'}'),
                        _detailRow('Mulai', user.subscriptionDetails != null ? df.format(user.subscriptionDetails!.startDate.toDate()) : '-'),
                        _detailRow('Berakhir', user.subscriptionEndDate != null ? df.format(user.subscriptionEndDate!.toDate()) : '-'),
                        _detailRow('Dibuat', user.createdAt != null ? df.format(user.createdAt!.toDate()) : '-'),
                        _detailRow('Aktivitas Terakhir', user.lastActivity != null ? df.format(user.lastActivity!.toDate()) : '-'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aksi Cepat Super Admin',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Perpanjang Masa Aktif',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _inkMuted),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: _surfaceSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedDays,
                        isExpanded: true,
                        isDense: true,
                        dropdownColor: _surface,
                        borderRadius: BorderRadius.circular(11),
                        icon: const Icon(Remix.arrow_down_s_line, size: 17, color: _inkMuted),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                        items: const [
                          DropdownMenuItem(
                            value: 7,
                            child: Text('+7 Hari', style: TextStyle(fontSize: 12.5, color: _inkPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 30,
                            child: Text('+30 Hari (1 Bulan)', style: TextStyle(fontSize: 12.5, color: _inkPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 90,
                            child: Text('+90 Hari (3 Bulan)', style: TextStyle(fontSize: 12.5, color: _inkPrimary)),
                          ),
                          DropdownMenuItem(
                            value: 365,
                            child: Text('+365 Hari (1 Tahun)', style: TextStyle(fontSize: 12.5, color: _inkPrimary)),
                          ),
                        ],
                        onChanged: (v) => setModalState(() => selectedDays = v ?? 30),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Catatan Admin (opsional)',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _inkMuted),
                  ),
                  const SizedBox(height: 5),
                  TextField(
                    controller: noteCtrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 12.5, color: _inkPrimary, height: 1.4),
                    decoration: InputDecoration(
                      hintText: 'Tulis catatan perpanjangan atau alasan perubahan...',
                      hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
                      filled: true,
                      fillColor: _surfaceSoft,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: BorderSide(color: _indigo.withValues(alpha: 0.35), width: 1.2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (hasPaidAccess)
                        TextButton.icon(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await controller.revokeSubscription(user, note: noteCtrl.text.trim());
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: _rose,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                          ),
                          icon: const Icon(Remix.forbid_line, size: 14.5, color: _rose),
                          label: const Text(
                            'Turunkan ke Free',
                            style: TextStyle(color: _rose, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: TextButton.styleFrom(
                              foregroundColor: _inkMuted,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                            child: const Text('Tutup', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () async {
                              Navigator.pop(ctx);
                              await controller.extendSubscription(user, selectedDays, note: noteCtrl.text.trim());
                            },
                            icon: const Icon(Remix.add_circle_line, size: 14.5),
                            label: Text('Perpanjang +$selectedDays Hr', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _emerald,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: _inkMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _inkPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
