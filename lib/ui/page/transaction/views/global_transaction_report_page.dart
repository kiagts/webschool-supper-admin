// global_transaction_report_page.dart
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:teraschool/model/finance/global_transaction_model.dart';
import 'package:teraschool/widget/institution_filter_bottom_sheet.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/global_transaction_report_controller.dart';

class GlobalTransactionReportPage extends StatefulWidget {
  const GlobalTransactionReportPage({super.key});

  @override
  State<GlobalTransactionReportPage> createState() => _GlobalTransactionReportPageState();
}

class _GlobalTransactionReportPageState extends State<GlobalTransactionReportPage> {
  late final GlobalTransactionReportController controller;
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

  static const List<Color> _chartPalette = [_indigo, _emerald, _amber, _violet, _cyan, _rose];

  @override
  void initState() {
    super.initState();
    controller = Get.put(GlobalTransactionReportController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<GlobalTransactionReportController>();
    super.dispose();
  }

  BoxDecoration _softCardDecoration({double radius = 14}) {
    return BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withOpacity(0.032),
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
              onRefresh: () => controller.fetchTransactions(resetPage: false),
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
              decoration: BoxDecoration(color: _emerald.withOpacity(0.12), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.exchange_dollar_line, size: 16, color: _emerald),
            ),
            const SizedBox(width: 10),
            const Text(
              'Global Transactions & Approvals',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text(
          'Super Admin Finance Console • Monitoring revenue & verifikasi transfer bank',
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w400, color: _inkMuted),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (controller.totalPendingCount.value > 0)
          _compactActionBtn(
            icon: Remix.bank_line,
            label: 'Pending (${controller.totalPendingCount.value})',
            isWarning: true,
            onTap: controller.quickFilterPendingBank,
          ),
        _buildInstitutionFilterButton(),
        _compactActionBtn(
          icon: controller.showCharts.value ? Remix.line_chart_fill : Remix.line_chart_line,
          label: controller.showCharts.value ? 'Sembunyikan Grafik' : 'Tampilkan Grafik',
          isActive: controller.showCharts.value,
          onTap: () => controller.showCharts.toggle(),
        ),
        _compactActionBtn(
          icon: Remix.refresh_line,
          label: 'Refresh',
          isPrimary: true,
          onTap: () => controller.fetchTransactions(resetPage: false),
        ),
      ],
    );

    if (isMobile) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [titleBlock, const SizedBox(height: 10), actions]);
    }

    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [titleBlock, actions]);
  }

  Widget _compactActionBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isPrimary = false,
    bool isActive = false,
    bool isWarning = false,
  }) {
    final bg = isPrimary
        ? _indigo
        : isWarning
        ? _amber.withOpacity(0.14)
        : (isActive ? _indigo.withOpacity(0.09) : _surface);
    final fg = isPrimary
        ? Colors.white
        : isWarning
        ? const Color(0xFFB45309)
        : (isActive ? _indigo : _inkPrimary);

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
    final cards = [
      _kpiTile(
        label: 'Total Revenue',
        value: controller.formatCompactCurrency(controller.totalSucceededRevenue.value),
        sub: 'Avg ticket: ${controller.formatCompactCurrency(controller.averageTicketSize.value)}',
        icon: Remix.wallet_3_line,
        accent: _emerald,
      ),
      _kpiTile(
        label: 'Pending Approval',
        value: '${controller.totalPendingCount.value} trx',
        sub: 'Nominal: ${controller.formatCompactCurrency(controller.totalPendingAmount.value)}',
        icon: Remix.bank_line,
        accent: _amber,
        onTap: controller.quickFilterPendingBank,
      ),
      _kpiTile(
        label: 'Success Rate',
        value: '${controller.successRatePercent.value.toStringAsFixed(1)}%',
        sub: '${controller.totalSucceededCount.value} dari ${controller.totalTransactions.value} trx',
        icon: Remix.pie_chart_2_line,
        accent: _indigo,
      ),
      _kpiTile(
        label: 'Failed / Refunded',
        value: '${controller.totalFailedOrRefunded.value} trx',
        sub: 'Ditolak, batal, atau refund',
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
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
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
        ),
      ),
    );
  }

  // =========================================================================
  // 3. INTERACTIVE BIG DATA CHARTS
  // =========================================================================
  Widget _buildAnalyticsSection(bool isMobile) {
    final revenueCard = _buildRevenueTrendCard();
    final breakdownCard = _buildBreakdownCard();

    if (isMobile) {
      return Column(children: [revenueCard, const SizedBox(height: 12), breakdownCard]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 7, child: revenueCard),
        const SizedBox(width: 12),
        Expanded(flex: 5, child: breakdownCard),
      ],
    );
  }

  Widget _buildRevenueTrendCard() {
    final data = controller.dailyRevenueSeries;

    return Container(
      height: 250,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: _softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Revenue Trend (14 Hari)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
          ),
          const Text('Pemasukan terverifikasi (IDR) • Interaktif saat di-hover / tap', style: TextStyle(fontSize: 10.5, color: _inkSubtle)),
          const SizedBox(height: 8),
          Expanded(
            child: SfCartesianChart(
              margin: EdgeInsets.zero,
              plotAreaBorderWidth: 0,
              trackballBehavior: TrackballBehavior(enable: true, activationMode: ActivationMode.singleTap, tooltipDisplayMode: TrackballDisplayMode.groupAllPoints, lineColor: _emerald.withOpacity(0.3)),
              tooltipBehavior: TooltipBehavior(enable: true, header: ''),
              primaryXAxis: const CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(color: _inkSubtle, fontSize: 10),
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
                SplineAreaSeries<TxTrendPoint, String>(
                  name: 'Revenue (IDR)',
                  dataSource: data.isEmpty ? [TxTrendPoint('-', 0, 0)] : data,
                  xValueMapper: (d, _) => d.label,
                  yValueMapper: (d, _) => d.revenue,
                  borderColor: _emerald,
                  borderWidth: 2,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_emerald.withOpacity(0.22), _emerald.withOpacity(0.01)]),
                  markerSettings: const MarkerSettings(isVisible: true, width: 5, height: 5, color: Colors.white, borderWidth: 1.6, borderColor: _emerald),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard() {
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
                tab == 0 ? 'Revenue per Kategori' : 'Revenue per Metode Bayar',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _miniTab('Kategori', tab == 0, () => controller.rightChartTab.value = 0),
                    _miniTab('Gateway', tab == 1, () => controller.rightChartTab.value = 1),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(child: tab == 0 ? _buildCategoryDonut() : _buildGatewayBar()),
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

  Widget _buildCategoryDonut() {
    final data = controller.categoryRevenueSeries;
    if (data.isEmpty)
      return const Center(
        child: Text('Belum ada revenue terverifikasi', style: TextStyle(fontSize: 12, color: _inkSubtle)),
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
                controller.formatCompactCurrency(controller.totalSucceededRevenue.value),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: _inkPrimary),
              ),
              const Text('Succeeded', style: TextStyle(fontSize: 9.5, color: _inkMuted)),
            ],
          ),
        ),
      ],
      series: <CircularSeries>[
        DoughnutSeries<TxMetricPoint, String>(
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

  Widget _buildGatewayBar() {
    final data = controller.gatewayRevenueSeries;
    if (data.isEmpty)
      return const Center(
        child: Text('Belum ada data gateway', style: TextStyle(fontSize: 12, color: _inkSubtle)),
      );
    return SfCartesianChart(
      margin: EdgeInsets.zero,
      plotAreaBorderWidth: 0,
      tooltipBehavior: TooltipBehavior(enable: true, header: ''),
      primaryXAxis: const CategoryAxis(
        majorGridLines: MajorGridLines(width: 0),
        axisLine: AxisLine(width: 0),
        maximumLabelWidth: 100,
        labelStyle: TextStyle(color: _inkPrimary, fontSize: 10.5),
      ),
      primaryYAxis: NumericAxis(
        minimum: 0,
        axisLine: const AxisLine(width: 0),
        majorTickLines: const MajorTickLines(size: 0),
        majorGridLines: const MajorGridLines(color: _hairline, dashArray: [3, 3]),
        numberFormat: NumberFormat.compact(locale: 'id_ID'),
        labelStyle: const TextStyle(color: _inkSubtle, fontSize: 10),
      ),
      series: <CartesianSeries>[
        BarSeries<TxMetricPoint, String>(
          name: 'Revenue',
          dataSource: data,
          xValueMapper: (d, _) => d.label,
          yValueMapper: (d, _) => d.value,
          pointColorMapper: (_, i) => _chartPalette[i % _chartPalette.length],
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
          width: 0.5,
        ),
      ],
    );
  }

  // =========================================================================
  // 4. COMPACT BORDERLESS DATA TABLE (ZERO UNWANTED LISTVIEW PADDING)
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
                  Icon(Remix.exchange_dollar_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Tidak ada transaksi ditemukan', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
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
                const double minTableWidth = 980;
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
          hintText: 'Cari Order ID, user, item, bank...',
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
          _statusPill('Pending', GlobalTransactionStatus.pending),
          _statusPill('Succeeded', GlobalTransactionStatus.succeeded),
          _statusPill('Failed', GlobalTransactionStatus.failed),
          _statusPill('Refunded', GlobalTransactionStatus.refunded),
          const SizedBox(width: 6),
          _gatewayPill('Bank / Manual', 'bank'),
          _gatewayPill('Midtrans', 'midtrans'),
          if (controller.selectedAgencyId.value != null || controller.selectedSchoolId.value != null || controller.selectedStatus.value != null || controller.selectedCategory.value != null || controller.selectedGatewayFilter.value != null || controller.searchQuery.value.isNotEmpty)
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

  Widget _statusPill(String label, GlobalTransactionStatus? status) {
    final active = controller.selectedStatus.value == status;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => controller.setStatusFilter(status),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(color: active ? _indigo.withOpacity(0.1) : _surfaceSoft, borderRadius: BorderRadius.circular(8)),
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
          ),
        ),
      ),
    );
  }

  Widget _gatewayPill(String label, String gwKey) {
    final active = controller.selectedGatewayFilter.value == gwKey;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => controller.setGatewayFilter(active ? null : gwKey),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(color: active ? _amber.withOpacity(0.14) : _surfaceSoft, borderRadius: BorderRadius.circular(8)),
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? const Color(0xFFB45309) : _inkMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      color: _surfaceSoft.withOpacity(0.75),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              'ORDER & USER',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              'ITEM & INSTITUSI',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'NOMINAL & METODE',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'STATUS & WAKTU',
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
            ),
          ),
          SizedBox(
            width: 132,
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

  Widget _buildDesktopRow(GlobalTransactionModel tx, int index) {
    final school = controller.schoolFor(tx);
    final agency = controller.agencyFor(tx);
    final df = DateFormat('dd MMM yy, HH:mm');
    final isPending = tx.status == GlobalTransactionStatus.pending;

    return InkWell(
      onTap: () => _showTransactionDetailDialog(tx),
      hoverColor: _indigo.withOpacity(0.025),
      child: Container(
        color: index.isOdd ? _surfaceSoft.withOpacity(0.35) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.orderId ?? tx.referenceId ?? tx.id,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, fontFamily: 'Monospace', color: _inkPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tx.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: _inkMuted),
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
                    tx.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tx.category.name.toUpperCase()} • ${school?.name ?? (tx.schoolId.isEmpty ? 'Global' : tx.schoolId)}${agency != null ? ' (${agency.name})' : ''}',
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
                    controller.formatCurrency(tx.amount, tx.currency),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(controller.isBankTransfer(tx) ? Remix.bank_line : Remix.secure_payment_line, size: 12, color: _inkSubtle),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tx.gateway,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, color: _inkMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(tx.status),
                  const SizedBox(height: 3),
                  Text(
                    df.format(tx.createdAt.toDate()),
                    style: const TextStyle(fontSize: 10.5, color: _inkSubtle, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 132,
              child: Align(
                alignment: Alignment.centerRight,
                child: isPending
                    ? Material(
                        color: _emerald,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: () => _showTransactionDetailDialog(tx),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8.5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Remix.checkbox_circle_line, size: 14, color: Colors.white),
                                SizedBox(width: 5),
                                Text(
                                  'Verifikasi',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Material(
                        color: _surfaceSoft,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          onTap: () => _showTransactionDetailDialog(tx),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8.5),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Remix.eye_line, size: 14, color: _inkPrimary),
                                SizedBox(width: 5),
                                Text(
                                  'Detail',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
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

  Widget _buildMobileRow(GlobalTransactionModel tx) {
    final df = DateFormat('dd MMM yy, HH:mm');
    final isPending = tx.status == GlobalTransactionStatus.pending;

    return InkWell(
      onTap: () => _showTransactionDetailDialog(tx),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tx.orderId ?? tx.id,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11.5, fontFamily: 'Monospace', color: _inkPrimary),
                  ),
                ),
                _buildStatusBadge(tx.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${tx.userName} • ${tx.itemName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.formatCurrency(tx.amount, tx.currency),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _indigo, fontFeatures: [FontFeature.tabularFigures()]),
                ),
                Text('${tx.gateway} • ${df.format(tx.createdAt.toDate())}', style: const TextStyle(fontSize: 10.5, color: _inkMuted)),
              ],
            ),
            if (isPending) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showTransactionDetailDialog(tx),
                  icon: const Icon(Remix.checkbox_circle_line, size: 15),
                  label: const Text('Tinjau & Verifikasi Pembayaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  style: ElevatedButton.styleFrom(backgroundColor: _emerald, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 10)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(GlobalTransactionStatus status) {
    final Color color = switch (status) {
      GlobalTransactionStatus.succeeded => _emerald,
      GlobalTransactionStatus.pending => _amber,
      GlobalTransactionStatus.failed || GlobalTransactionStatus.cancelled => _rose,
      GlobalTransactionStatus.refunded => _violet,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 3),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        status.name.toUpperCase(),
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
  // 5. SERVER-SIDE BOTTOMSHEET & BANK APPROVAL MODAL
  // =========================================================================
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

  void _showTransactionDetailDialog(GlobalTransactionModel tx) {
    final school = controller.schoolFor(tx);
    final agency = controller.agencyFor(tx);
    final proofUrl = controller.extractProofUrl(tx);
    final df = DateFormat('dd MMM yyyy, HH:mm');
    final noteCtrl = TextEditingController();
    final isPending = tx.status == GlobalTransactionStatus.pending;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 490,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detail Global Transaction',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _inkPrimary),
                    ),
                    _buildStatusBadge(tx.status),
                  ],
                ),
                const SizedBox(height: 12),
                _detailRow('Order ID', tx.orderId ?? tx.id),
                if (tx.referenceId != null) _detailRow('Reference ID', tx.referenceId!),
                _detailRow('User', tx.userName),
                _detailRow('Pengirim', tx.senderName),
                _detailRow('Sekolah', school?.name ?? (tx.schoolId.isEmpty ? 'Global' : tx.schoolId)),
                _detailRow('Agency', agency?.name ?? '-'),
                _detailRow('Item', '${tx.itemName} (${tx.category.name})'),
                _detailRow('Nominal', controller.formatCurrency(tx.amount, tx.currency)),
                _detailRow('Metode / Gateway', tx.gateway),
                _detailRow('Dibuat', df.format(tx.createdAt.toDate())),
                if (tx.completedAt != null) _detailRow('Selesai', df.format(tx.completedAt!.toDate())),
                if (tx.description != null && tx.description!.isNotEmpty) _detailRow('Deskripsi', tx.description!),

                if (proofUrl != null) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Bukti Transfer',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _inkPrimary),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: proofUrl,
                      height: 210,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      placeholder: (_, _) => Container(
                        height: 140,
                        color: _surfaceSoft,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (_, _, _) => Container(
                        height: 70,
                        color: _surfaceSoft,
                        child: const Center(child: Text('Gagal memuat gambar bukti')),
                      ),
                    ),
                  ),
                ],

                if (tx.gatewayMetadata.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Metadata Gateway',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: _inkMuted),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: _surfaceSoft, borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: tx.gatewayMetadata.entries.where((e) => e.value != null && e.value.toString().isNotEmpty).map((e) => Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 11, color: _inkPrimary))).toList(),
                    ),
                  ),
                ],

                if (isPending) ...[
                  const Divider(height: 22, color: _hairline),
                  const Text(
                    'Persetujuan Super Admin (Bank / Manual)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(
                      labelText: 'Catatan Admin / Alasan Penolakan',
                      hintText: 'Contoh: Mutasi BCA terverifikasi a.n ...',
                      filled: true,
                      fillColor: _surfaceSoft,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () async {
                          final reason = noteCtrl.text.trim().isEmpty ? 'Ditolak oleh Super Admin' : noteCtrl.text.trim();
                          Navigator.pop(ctx);
                          await controller.rejectTransaction(tx, reason: reason);
                        },
                        icon: const Icon(Remix.close_circle_line, size: 15, color: _rose),
                        label: const Text(
                          'Tolak',
                          style: TextStyle(color: _rose, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                        style: TextButton.styleFrom(backgroundColor: _rose.withOpacity(0.08), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await controller.approveTransaction(tx, adminNote: noteCtrl.text.trim());
                        },
                        icon: const Icon(Remix.checkbox_circle_line, size: 15),
                        label: const Text('Setujui Pembayaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                        style: ElevatedButton.styleFrom(backgroundColor: _emerald, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
                      ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
                  ),
                ],
              ],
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
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 11.5, color: _inkMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
