import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/marketplace/ebook/public_ebook_model.dart';
import '../controllers/public_ebook_list_controller.dart';
import 'public_ebook_form_page.dart';

class PublicEbookListPage extends StatefulWidget {
  const PublicEbookListPage({super.key});

  @override
  State<PublicEbookListPage> createState() => _PublicEbookListPageState();
}

class _PublicEbookListPageState extends State<PublicEbookListPage> {
  late PublicEbookListController controller;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();

  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFFE56A63);
  final Color _tableHeaderBg = const Color(0xFFF1F4F8);

  @override
  void initState() {
    super.initState();
    controller = Get.put(PublicEbookListController(context: context));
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
    Get.delete<PublicEbookListController>();
    super.dispose();
  }

  String _formatNumber(num? value) {
    if (value == null) return '0';
    return value.toStringAsFixed(0).replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), '.');
  }

  Widget _buildCover(String? url, {double width = 45, double height = 65}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: (url != null && url.isNotEmpty)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Icon(Remix.book_3_line, color: Colors.grey.shade400, size: width * 0.5),
              ),
            )
          : Icon(Remix.book_3_line, color: Colors.grey.shade400, size: width * 0.5),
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
                      child: Text('No Ebooks found', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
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
              'Public Ebooks',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage digital books, pricing, and metadata', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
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
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: 'Search title...',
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
  }

  Widget _buildAddButton({bool iconOnly = false}) {
    return SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () async {
          await pushGlobalScreen(widget: const PublicEbookFormPage());
          controller.refreshData();
        },
        backgroundColor: _primarySoft,
        hoverColor: _primarySoft.withValues(alpha: 0.85),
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
                  'New Ebook',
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

  Widget _buildMobileListItem(PublicEbookModel data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCover(data.coverImage, width: 60, height: 85),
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
                    Text(data.author ?? 'Unknown Author', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (data.format != null) _buildBadge(text: data.format!.toUpperCase(), icon: Remix.file_paper_2_line, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
                        if (data.categoryName != null) _buildBadge(text: data.categoryName!, icon: Remix.price_tag_3_line, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                        // 🔹 Badge status Premium
                        if (data.isPremium == true)
                          _buildBadge(
                            text: 'PREMIUM',
                            icon: Remix.vip_crown_2_line,
                            bgColor: const Color(0xFFFFF3D6),
                            textColor: const Color(0xFFD97706),
                          ),
                        _buildBadge(text: data.isFree == true ? 'FREE' : 'Rp ${_formatNumber(data.price)}', bgColor: Colors.grey.shade100, textColor: Colors.black87),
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
              Row(
                children: [
                  Text(
                    'Publish',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 24,
                    child: Transform.scale(
                      scale: 0.8,
                      child: CupertinoSwitch(activeTrackColor: _primarySoft, value: data.status == 'published', onChanged: (v) => controller.togglePublishStatus(data, v)),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _actionButton(
                    icon: Remix.edit_line,
                    bgColor: const Color(0xFFFFF0F0),
                    iconColor: _primarySoft,
                    onTap: () async {
                      await pushGlobalScreen(widget: PublicEbookFormPage(ebook: data));
                      controller.refreshData();
                    },
                  ),
                  const SizedBox(width: 8),
                  _actionButton(
                    icon: Remix.delete_bin_line,
                    bgColor: const Color(0xFFFFF0F0),
                    iconColor: Colors.red,
                    onTap: () {
                      NotificationWidget(title: 'Delete Ebook', description: 'Are you sure?').deleteAlert(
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
          _tableCell('Ebook Info', flex: 3, isHeader: true),
          _tableCell('Details', flex: 2, isHeader: true),
          _tableCell('Price & Access', flex: 1, isHeader: true),
          _tableCell('Published', width: 90, isHeader: true, align: Alignment.center),
          _tableCell('Actions', width: 90, isHeader: true, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(PublicEbookModel data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                _buildCover(data.coverImage, width: 40, height: 55),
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
                      Text(data.author ?? 'Unknown Author', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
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
                if (data.format != null && data.format!.isNotEmpty) _buildBadge(text: data.format!.toUpperCase(), icon: Remix.file_paper_2_line, bgColor: const Color(0xFFF0F4FF), textColor: const Color(0xFF5B8DEF)),
                if (data.categoryName != null && data.categoryName!.isNotEmpty) _buildBadge(text: data.categoryName!, icon: Remix.price_tag_3_line, bgColor: const Color(0xFFFFF4E5), textColor: const Color(0xFFF59E0B)),
                // 🔹 Badge status Premium pada baris tabel
                if (data.isPremium == true)
                  _buildBadge(
                    text: 'PREMIUM',
                    icon: Remix.vip_crown_2_line,
                    bgColor: const Color(0xFFFFF3D6),
                    textColor: const Color(0xFFD97706),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              data.isFree == true ? 'FREE' : 'Rp ${_formatNumber(data.price)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF23C16B)),
            ),
          ),
          SizedBox(
            width: 90,
            child: Center(
              child: Transform.scale(
                scale: 0.85,
                child: CupertinoSwitch(activeTrackColor: _primarySoft, value: data.status == 'published', onChanged: (v) => controller.togglePublishStatus(data, v)),
              ),
            ),
          ),
          SizedBox(
            width: 90,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _actionButton(
                  icon: Remix.edit_line,
                  bgColor: const Color(0xFFFFF0F0),
                  iconColor: _primarySoft,
                  onTap: () async {
                    await pushGlobalScreen(widget: PublicEbookFormPage(ebook: data));
                    controller.refreshData();
                  },
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Remix.delete_bin_line,
                  bgColor: const Color(0xFFFFF0F0),
                  iconColor: Colors.red,
                  onTap: () {
                    NotificationWidget(title: 'Delete Ebook', description: 'Are you sure?').deleteAlert(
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
          if (icon != null) ...[Icon(icon, size: 10, color: textColor), const SizedBox(width: 4)],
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
