// forum_post_list_screen.dart
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/forum/forum_post_model.dart';
import '../controllers/forum_post_list_controller.dart';
import 'forum_topic_list_screen.dart';

class ForumPostListScreen extends StatefulWidget {
  const ForumPostListScreen({super.key});

  @override
  State<ForumPostListScreen> createState() => _ForumPostListScreenState();
}

class _ForumPostListScreenState extends State<ForumPostListScreen> {
  late ForumPostListController controller;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();
  final _numFmt = NumberFormat.decimalPattern('id_ID');

  // === Soft Modern Palette ===
  static const Color _bgScaffold = Color(0xFFF6F8FC);
  static const Color _surface = Colors.white;
  static const Color _tonalSurface = Color(0xFFF3F5FA);
  static const Color _hairline = Color(0xFFF1F5F9);
  static const Color _inkPrimary = Color(0xFF0F172A);
  static const Color _inkSecondary = Color(0xFF64748B);
  static const Color _inkMuted = Color(0xFF94A3B8);
  static const Color _primary = Color(0xFF4F46E5);
  static const Color _emerald = Color(0xFF10B981);
  static const Color _sky = Color(0xFF0EA5E9);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _danger = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    controller = Get.put(ForumPostListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));

    _scrollController.addListener(() {
      if (_scrollController.hasClients && _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 220 && controller.hasMorePages.value && !controller.isLoadingMore.value) {
        controller.clientPaginate();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    Get.delete<ForumPostListController>();
    super.dispose();
  }

  BoxDecoration _cardDecoration({double radius = 14, Color color = _surface}) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: _inkPrimary.withValues(alpha: 0.032),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isMobile = width < 820;

    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Obx(
        () => RefreshIndicator(
          color: _primary,
          onRefresh: controller.refreshData,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 18, isMobile ? 14 : 22, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isMobile),
                const SizedBox(height: 14),
                _buildStatsGrid(width),
                const SizedBox(height: 14),
                _buildToolbar(isMobile),
                const SizedBox(height: 14),
                _buildContentSection(isMobile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // HEADER
  // ==========================================
  Widget _buildHeader(bool isMobile) {
    final titleBlock = Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Remix.discuss_line, size: 18, color: _primary),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Community Forum',
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
              ),
              const SizedBox(height: 1),
              Text(
                'Pantau diskusi komunitas, topik aktif, dan moderasi postingan',
                style: const TextStyle(fontSize: 12, color: _inkSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTopicButton(compact: isMobile),
        const SizedBox(width: 8),
        _buildRefreshButton(),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 8),
              actions,
            ],
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 16),
        actions,
      ],
    );
  }

  Widget _buildTopicButton({required bool compact}) {
    return SizedBox(
      height: 38,
      child: DynamicButton(
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const ForumTopicListScreen()),
          );
        },
        backgroundColor: _primary,
        hoverColor: _primary.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(10),
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
        builder: (isHovered) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.folder_2_line, size: 15.5, color: Colors.white),
            if (!compact) ...[
              const SizedBox(width: 6),
              const Text(
                'Kelola Topik',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.white),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRefreshButton() {
    return SizedBox(
      height: 38,
      child: DynamicButton(
        onTap: () => controller.refreshData(),
        backgroundColor: _surface,
        hoverColor: _tonalSurface,
        borderRadius: BorderRadius.circular(10),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        builder: (isHovered) => const Icon(Remix.refresh_line, size: 16, color: _inkPrimary),
      ),
    );
  }

  // ==========================================
  // KPI STATISTICS GRID
  // ==========================================
  Widget _buildStatsGrid(double width) {
    final int crossCount = width < 640 ? 2 : 4;
    final items = [
      _StatItem(
        label: 'Total Postingan',
        value: _numFmt.format(controller.totalPosts.value),
        sub: '${_numFmt.format(controller.uniqueTopics.value)} topik aktif',
        icon: Remix.article_line,
        accent: _primary,
      ),
      _StatItem(
        label: 'Disematkan',
        value: _numFmt.format(controller.pinnedPosts.value),
        sub: 'Postingan prioritas',
        icon: Remix.pushpin_2_line,
        accent: _amber,
      ),
      _StatItem(
        label: 'Total Balasan',
        value: _numFmt.format(controller.totalReplies.value),
        sub: '${_numFmt.format(controller.totalUpvotes.value)} dukungan upvote',
        icon: Remix.chat_3_line,
        accent: _emerald,
      ),
      _StatItem(
        label: 'Total Tayangan',
        value: _numFmt.format(controller.totalViews.value),
        sub: 'Akumulasi views forum',
        icon: Remix.eye_line,
        accent: _sky,
      ),
    ];

    if (crossCount == 4) {
      return Row(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            Expanded(child: _buildStatCard(items[i])),
            if (i != items.length - 1) const SizedBox(width: 12),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(items[0])),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard(items[1])),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildStatCard(items[2])),
            const SizedBox(width: 10),
            Expanded(child: _buildStatCard(items[3])),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(_StatItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: _cardDecoration(radius: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 17, color: item.accent),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: _inkSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w600,
                    color: _inkPrimary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  item.sub,
                  style: const TextStyle(fontSize: 11, color: _inkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TOOLBAR (SEARCH + FILTER CHIPS)
  // ==========================================
  Widget _buildToolbar(bool isMobile) {
    final filterChips = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterPill('all', 'Semua', controller.totalPosts.value),
          const SizedBox(width: 6),
          _filterPill('pinned', 'Disematkan', controller.pinnedPosts.value),
          const SizedBox(width: 6),
          _filterPill('active', 'Ada Balasan', null),
        ],
      ),
    );

    final searchField = SizedBox(
      height: 38,
      width: isMobile ? double.infinity : 280,
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
        decoration: InputDecoration(
          hintText: 'Cari judul, penulis, atau topik…',
          hintStyle: const TextStyle(color: _inkMuted, fontSize: 12.5),
          prefixIcon: const Icon(Remix.search_line, color: _inkMuted, size: 15.5),
          suffixIcon: controller.searchQuery.value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Remix.close_line, size: 15, color: _inkMuted),
                  onPressed: () {
                    _searchCtrl.clear();
                    controller.search('');
                  },
                )
              : null,
          filled: true,
          fillColor: _tonalSurface,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: _primary.withValues(alpha: 0.35), width: 1.2),
          ),
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: _cardDecoration(radius: 14),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                searchField,
                const SizedBox(height: 10),
                filterChips,
              ],
            )
          : Row(
              children: [
                Expanded(child: filterChips),
                const SizedBox(width: 12),
                searchField,
              ],
            ),
    );
  }

  Widget _filterPill(String key, String label, int? count) {
    final bool active = controller.statusFilter.value == key;
    return InkWell(
      onTap: () => controller.setStatusFilter(key),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: active ? _primary.withValues(alpha: 0.1) : _tonalSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? _primary : _inkSecondary,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: active ? _primary.withValues(alpha: 0.15) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _numFmt.format(count),
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: active ? _primary : _inkSecondary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CONTENT SECTION (TABLE / MOBILE LIST)
  // ==========================================
  Widget _buildContentSection(bool isMobile) {
    if (controller.firstLoading.value) {
      return Container(
        height: 260,
        decoration: _cardDecoration(radius: 14),
        child: const Center(child: LoadingAnimationWidget()),
      );
    }

    if (controller.filteredItems.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        decoration: _cardDecoration(radius: 14),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: _tonalSurface, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Remix.discuss_line, size: 20, color: _inkMuted),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tidak ada postingan forum ditemukan',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: _inkPrimary),
            ),
            const SizedBox(height: 4),
            const Text(
              'Coba ubah kata kunci pencarian atau filter status di atas.',
              style: TextStyle(fontSize: 12, color: _inkSecondary),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: _cardDecoration(radius: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMobile) _buildTableHeader(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: controller.filteredItems.length,
            separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1, color: _hairline),
            itemBuilder: (ctx, idx) {
              final post = controller.filteredItems[idx];
              return isMobile ? _buildMobileListItem(post, idx) : _buildDesktopTableRow(post, idx);
            },
          ),
          if (controller.isLoadingMore.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
            )
          else if (controller.hasMorePages.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: TextButton.icon(
                  onPressed: controller.clientPaginate,
                  icon: const Icon(Remix.arrow_down_s_line, size: 16, color: _primary),
                  label: Text(
                    'Muat lebih banyak (${controller.filteredItems.length}/${controller.totalFilteredCount.value})',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _primary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      color: _tonalSurface,
      child: Row(
        children: [
          _tableHeaderCell('#', width: 42, align: Alignment.center),
          _tableHeaderCell('Postingan', flex: 4),
          _tableHeaderCell('Penulis & Topik', flex: 2),
          _tableHeaderCell('Interaksi', flex: 2),
          _tableHeaderCell('Aksi', width: 92, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _tableHeaderCell(String text, {int? flex, double? width, Alignment align = Alignment.centerLeft}) {
    final child = Align(
      alignment: align,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkSecondary, letterSpacing: 0.4),
      ),
    );
    if (width != null) return SizedBox(width: width, child: child);
    return Expanded(flex: flex ?? 1, child: child);
  }

  Widget _buildDesktopTableRow(ForumPostModel post, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Center(
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: _tonalSurface, borderRadius: BorderRadius.circular(7)),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: _inkSecondary,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (post.isPinned) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _amber.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Remix.pushpin_2_fill, size: 11, color: _amber),
                              SizedBox(width: 3),
                              Text(
                                'PIN',
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: _amber),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          post.title,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: _tonalSurface, borderRadius: BorderRadius.circular(5)),
                        child: Text(
                          post.type.toUpperCase(),
                          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: _inkSecondary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Remix.eye_line, size: 12.5, color: _inkMuted),
                      const SizedBox(width: 4),
                      Text(
                        '${_numFmt.format(post.views ?? 0)} tayangan',
                        style: const TextStyle(fontSize: 11.5, color: _inkSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.authorName,
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: _primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      post.topicName,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _metricPill(Remix.arrow_up_s_line, _numFmt.format(post.upvotes ?? 0), _emerald),
                _metricPill(Remix.chat_3_line, _numFmt.format(post.replies ?? 0), _sky),
              ],
            ),
          ),
          SizedBox(
            width: 92,
            child: Center(child: _deleteActionButton(post)),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileListItem(ForumPostModel post, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(color: _tonalSurface, borderRadius: BorderRadius.circular(7)),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkSecondary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (post.isPinned) ...[
                          const Icon(Remix.pushpin_2_fill, size: 13, color: _amber),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            post.title,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${post.authorName} · ${post.topicName}',
                      style: const TextStyle(fontSize: 12, color: _inkSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _metricPill(Remix.arrow_up_s_line, _numFmt.format(post.upvotes ?? 0), _emerald),
                  _metricPill(Remix.chat_3_line, _numFmt.format(post.replies ?? 0), _sky),
                  _metricPill(Remix.eye_line, _numFmt.format(post.views ?? 0), _inkSecondary),
                ],
              ),
              _deleteActionButton(post),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricPill(IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deleteActionButton(ForumPostModel post) {
    return Tooltip(
      message: 'Hapus postingan',
      child: InkWell(
        onTap: () {
          NotificationWidget(
            title: 'Delete Post',
            description: 'Are you sure want to delete this forum post?',
          ).deleteAlert(
            context: context,
            onConfirm: () async => await controller.deleteData(data: post, context: context),
          );
        },
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: _danger.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Remix.delete_bin_line, size: 14.5, color: _danger),
              SizedBox(width: 4),
              Text(
                'Hapus',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: _danger),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color accent;

  const _StatItem({
    required this.label,
    required this.value,
    required this.sub,
    required this.icon,
    required this.accent,
  });
}
