import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/competition/public_competition_model.dart';
import '../controllers/public_competition_list_controller.dart';
import 'public_competition_form_page.dart';
import 'public_competition_stages_screen.dart';
import 'competition_voucher_management_screen.dart'; // 🔹 IMPORT SCREEN VOUCHER

class PublicCompetitionListPage extends StatefulWidget {
  const PublicCompetitionListPage({super.key});

  @override
  State<PublicCompetitionListPage> createState() => _PublicCompetitionListPageState();
}

class _PublicCompetitionListPageState extends State<PublicCompetitionListPage> {
  late PublicCompetitionListController controller;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();

  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _tableHeaderBg = const Color(0xFFF1F4F8);

  @override
  void initState() {
    super.initState();
    controller = Get.put(PublicCompetitionListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9 && controller.hasMorePages.value && !controller.isLoadingMore.value) {
        controller.clientPaginate();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    Get.delete<PublicCompetitionListController>();
    super.dispose();
  }

  String _formatNumber(num? value) {
    if (value == null) return '0';
    return value.toStringAsFixed(0).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.');
  }

  Widget _buildThumbnail(String? url, {double size = 50}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: (url != null && url.isNotEmpty)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(Remix.image_line, color: Colors.grey.shade400, size: size * 0.5),
              ),
            )
          : Icon(Remix.image_line, color: Colors.grey.shade400, size: size * 0.5),
    );
  }

  // 🔹 HELPER TAMPILAN STATUS DENGAN FIX RENDERFLEX OVERFLOW 🔹
  Widget _buildStatusSelector(PublicCompetitionModel data) {
    Color getStatusColor(CompetitionStatus? status) {
      switch (status) {
        case CompetitionStatus.published:
          return const Color(0xFF23C16B);
        case CompetitionStatus.draft:
          return Colors.grey.shade600;
        case CompetitionStatus.registration:
          return const Color(0xFF5B8DEF);
        case CompetitionStatus.completed:
          return const Color(0xFFF59E0B);
        case CompetitionStatus.cancelled:
          return Colors.red;
        default:
          return Colors.grey;
      }
    }

    String getStatusText(CompetitionStatus? status) {
      return PublicCompetitionModel.competitionStatusString(status)?.toUpperCase() ?? 'UNKNOWN';
    }

    return PopupMenuButton<CompetitionStatus>(
      initialValue: data.status,
      tooltip: 'Ubah Status',
      onSelected: (newStatus) => controller.changeStatus(data, newStatus),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => CompetitionStatus.values.map((status) {
        return PopupMenuItem<CompetitionStatus>(
          value: status,
          child: Row(
            children: [
              Icon(Icons.circle, size: 10, color: getStatusColor(status)),
              const SizedBox(width: 8),
              Text(getStatusText(status), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: getStatusColor(data.status).withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: getStatusColor(data.status).withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 8, color: getStatusColor(data.status)),
            const SizedBox(width: 6),
            // 🔹 DITAMBAHKAN FLEXIBLE UNTUK MENCEGAH OVERFLOW
            Flexible(
              child: Text(
                getStatusText(data.status),
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: getStatusColor(data.status), letterSpacing: 0.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Remix.arrow_down_s_line, size: 12, color: getStatusColor(data.status)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 850;

    return Obx(
      () => Scaffold(
        backgroundColor: _bgScaffold,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: controller.firstLoading.value
                  ? const LoadingAnimationWidget()
                  : controller.filteredItems.isEmpty
                  ? Center(
                      child: Text('No competitions found', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: isMobile ? _buildMobileListView() : _buildDesktopTableView(),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Competitions & Events',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage public survival stages and events', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        Row(
          children: [
            _buildSearchField(width: 240),
            const SizedBox(width: 12),
            _buildAddButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return Row(
      children: [
        Expanded(child: _buildSearchField()),
        const SizedBox(width: 12),
        _buildAddButton(iconOnly: true),
      ],
    );
  }

  Widget _buildSearchField({double? width}) {
    return SizedBox(
      width: width,
      height: 40,
      child: TextField(
        controller: _searchCtrl,
        style: AppDecoration.inputTextStyle(context),
        decoration: AppDecoration.customInputDecoration(
          context,
          hintText: 'Search title...',
          prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
          borderRadius: 8,
          bgColor: Colors.white,
        ).copyWith(isDense: true),
      ),
    );
  }

  Widget _buildAddButton({bool iconOnly = false}) {
    return SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () async {
          await pushGlobalScreen(widget: const PublicCompetitionFormPage());
          controller.refreshData();
        },
        backgroundColor: _primarySoft,
        hoverColor: _primarySoft.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        padding: EdgeInsets.symmetric(horizontal: iconOnly ? 14 : 16),
        builder: (isHovered) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Remix.add_line, size: 16, color: Colors.white),
              if (!iconOnly) ...[
                const SizedBox(width: 6),
                const Text(
                  'New',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMobileListView() {
    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      itemCount: controller.filteredItems.length + (controller.isLoadingMore.value ? 1 : 0),
      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
      itemBuilder: (ctx, idx) {
        if (idx == controller.filteredItems.length) {
          return const Center(
            child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
          );
        }
        return _buildMobileListItem(controller.filteredItems[idx]);
      },
    );
  }

  Widget _buildDesktopTableView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTableHeader(),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: controller.filteredItems.length + (controller.isLoadingMore.value ? 1 : 0),
            separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (ctx, idx) {
              if (idx == controller.filteredItems.length) {
                return const Center(
                  child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
                );
              }
              return _buildDesktopTableRow(controller.filteredItems[idx]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileListItem(PublicCompetitionModel data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumbnail(data.bannerImage, size: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.title ?? '-',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.description ?? '',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (data.isPremium == true) _buildBadge(text: 'Premium', icon: Remix.vip_crown_fill, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                        if (data.accessibility == 'private') _buildBadge(text: 'Private', icon: Remix.lock_password_line, bgColor: const Color(0xFFF3E8FF), textColor: const Color(0xFF9333EA)),
                        _buildBadge(text: data.isFree == true ? 'FREE' : 'Rp ${_formatNumber(data.fee)}', bgColor: Colors.grey.shade100, textColor: Colors.black87),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildStatusSelector(data)),
              const SizedBox(width: 12),
              Row(
                children: [
                  _actionButton(
                    // 🔹 ARAHKAN KE VOUCHER MANAGEMENT SCREEN
                    icon: Remix.coupon_3_line,
                    bgColor: const Color(0xFFE8FAF0),
                    iconColor: const Color(0xFF23C16B),
                    onTap: () => pushGlobalScreen(widget: CompetitionVoucherManagementScreen(competition: data)),
                  ),
                  const SizedBox(width: 8),
                  _actionButton(
                    icon: Remix.stack_line,
                    bgColor: const Color(0xFFF0F4FF),
                    iconColor: const Color(0xFF5B8DEF),
                    onTap: () => pushGlobalScreen(widget: PublicCompetitionStagesScreen(competition: data)),
                  ),
                  const SizedBox(width: 8),
                  _actionButton(
                    icon: Remix.edit_line,
                    bgColor: const Color(0xFFFFF0F0),
                    iconColor: _primarySoft,
                    onTap: () async {
                      await pushGlobalScreen(widget: PublicCompetitionFormPage(competition: data));
                      controller.refreshData();
                    },
                  ),
                  const SizedBox(width: 8),
                  _actionButton(
                    icon: Remix.delete_bin_line,
                    bgColor: const Color(0xFFFFF0F0),
                    iconColor: Colors.red,
                    onTap: () {
                      NotificationWidget(title: 'Delete Competition', description: 'Are you sure?').deleteAlert(
                        context: context,
                        onConfirm: () async => await controller.deleteData(data: data, context: context),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _tableHeaderBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
      ),
      child: Row(
        children: [
          _tableCell('Event Info', flex: 3, isHeader: true),
          _tableCell('Access Rules', flex: 2, isHeader: true),
          _tableCell('Status', width: 130, isHeader: true, align: Alignment.center), // 🔹 DIPERLEBAR MENJADI 130
          _tableCell('Actions', width: 160, isHeader: true, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(PublicCompetitionModel data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                _buildThumbnail(data.bannerImage, size: 45),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        data.title ?? '-',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.targetAudience?.join(', ').toUpperCase() ?? '-',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (data.isPremium == true) _buildBadge(text: 'Premium', icon: Remix.vip_crown_fill, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                if (data.accessibility == 'private') _buildBadge(text: 'Private', icon: Remix.lock_password_line, bgColor: const Color(0xFFF3E8FF), textColor: const Color(0xFF9333EA)),
                _buildBadge(text: data.isFree == true ? 'FREE' : 'Rp ${_formatNumber(data.fee)}', bgColor: Colors.grey.shade100, textColor: Colors.black87),
              ],
            ),
          ),
          SizedBox(
            width: 130, // 🔹 DIPERLEBAR MENJADI 130
            child: Center(
              child: _buildStatusSelector(data),
            ),
          ),
          SizedBox(
            width: 160,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _actionButton(
                  // 🔹 ARAHKAN KE VOUCHER MANAGEMENT SCREEN
                  icon: Remix.coupon_3_line,
                  bgColor: const Color(0xFFE8FAF0),
                  iconColor: const Color(0xFF23C16B),
                  onTap: () => pushGlobalScreen(widget: CompetitionVoucherManagementScreen(competition: data)),
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Remix.stack_line,
                  bgColor: const Color(0xFFF0F4FF),
                  iconColor: const Color(0xFF5B8DEF),
                  onTap: () {
                    pushGlobalScreen(widget: PublicCompetitionStagesScreen(competition: data));
                  },
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Remix.edit_line,
                  bgColor: const Color(0xFFFFF0F0),
                  iconColor: _primarySoft,
                  onTap: () async {
                    await pushGlobalScreen(widget: PublicCompetitionFormPage(competition: data));
                    controller.refreshData();
                  },
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Remix.delete_bin_line,
                  bgColor: const Color(0xFFFFF0F0),
                  iconColor: Colors.red,
                  onTap: () {
                    NotificationWidget(title: 'Delete Event', description: 'Are you sure?').deleteAlert(
                      context: context,
                      onConfirm: () async => await controller.deleteData(data: data, context: context),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge({required String text, IconData? icon, required Color bgColor, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textColor),
          ),
        ],
      ),
    );
  }

  Widget _tableCell(String text, {int? flex, double? width, bool isHeader = false, Alignment align = Alignment.centerLeft}) {
    final textWidget = Align(
      alignment: align,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal, color: isHeader ? Colors.grey.shade600 : Colors.black87),
      ),
    );
    if (width != null) return SizedBox(width: width, child: textWidget);
    return Expanded(flex: flex ?? 1, child: textWidget);
  }

  Widget _actionButton({required IconData icon, required Color bgColor, required Color iconColor, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: iconColor),
      ),
    );
  }
}
