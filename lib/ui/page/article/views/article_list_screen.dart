// article_list_screen.dart
import 'dart:ui';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/article/article_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../controllers/article_list_controller.dart';
import 'article_form_screen.dart';

class ArticleListScreen extends StatefulWidget {
  const ArticleListScreen({super.key});

  @override
  State<ArticleListScreen> createState() => _ArticleListScreenState();
}

class _ArticleListScreenState extends State<ArticleListScreen> {
  late final ArticleListController controller;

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
    controller = Get.put(ArticleListController(context: context));
  }

  @override
  void dispose() {
    Get.delete<ArticleListController>();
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
              child: const Icon(Remix.article_line, size: 16, color: _indigo),
            ),
            const SizedBox(width: 10),
            const Text(
              'Article Management',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Kelola artikel publik, berita pendidikan, dan kategori tag', style: TextStyle(fontSize: 11.5, color: _inkMuted)),
      ],
    );

    final addBtn = Material(
      color: _indigo,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: () async {
          await pushGlobalScreen(widget: const ArticleFormScreen());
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
                'Tulis Artikel',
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
      _kpiCard('Total Articles', '${controller.totalArticles.value}', 'Artikel tersimpan', Remix.article_line, _indigo),
      _kpiCard('Terbit Bulan Ini', '+${controller.publishedThisMonth.value}', 'Publikasi bulan berjalan', Remix.calendar_check_line, _emerald),
      _kpiCard('Unique Tags', '${controller.uniqueTagsCount.value}', 'Topik terindeks', Remix.hashtag, _purple),
      _kpiCard('Artikel Bertag', '${controller.taggedArticlesCount.value}', 'Terorganisir dengan tag', Remix.price_tag_3_line, _amber),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 36,
                        child: TextField(
                          controller: controller.searchController,
                          style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
                          decoration: InputDecoration(
                            hintText: 'Cari judul artikel atau tag...',
                            hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
                            prefixIcon: const Icon(Remix.search_line, size: 15, color: _inkSubtle),
                            filled: true,
                            fillColor: _surfaceSoft,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${controller.filteredItems.length} artikel',
                      style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
                if (controller.availableTags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _tagPill('Semua Tag', controller.selectedTag.value == null, () => controller.setTagFilter(null)),
                        ...controller.availableTags
                            .take(12)
                            .map(
                              (t) => _tagPill('#$t', controller.selectedTag.value == t, () => controller.setTagFilter(t)),
                            ),
                      ],
                    ),
                  ),
                ],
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
                  Icon(Remix.article_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Belum ada artikel', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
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
                            'JUDUL ARTIKEL',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'TAGS',
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'TERBIT',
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
                  itemBuilder: (_, i) => _buildRow(controller.filteredItems[i], i, isMobile),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _tagPill(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5.5),
          decoration: BoxDecoration(color: active ? _indigo.withOpacity(0.1) : _surfaceSoft, borderRadius: BorderRadius.circular(8)),
          child: Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(ArticleModel article, int index, bool isMobile) {
    final df = DateFormat('dd MMM yyyy');
    final pubDate = article.publishedAt != null ? df.format(article.publishedAt!.toDate()) : '-';
    final List<String> texts = article.body.where((e) => e['type'] == 'text').map((e) => AppHelper.deltaStringToPlain(e['content'] ?? '')).toList();
    final String plainPreview = texts.isNotEmpty ? texts.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim() : '';

    return Container(
      color: index.isOdd ? _surfaceSoft.withOpacity(0.35) : Colors.transparent,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 18, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _inkPrimary),
                ),
                if (plainPreview.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    plainPreview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _inkMuted),
                  ),
                ],
                if (isMobile) ...[
                  const SizedBox(height: 4),
                  Text(pubDate, style: const TextStyle(fontSize: 10.5, color: _inkSubtle)),
                ],
              ],
            ),
          ),
          if (!isMobile)
            Expanded(
              flex: 3,
              child: article.tags.isEmpty
                  ? const Text('-', style: TextStyle(fontSize: 11.5, color: _inkSubtle))
                  : Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: article.tags.take(3).map((t) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(color: _indigo.withOpacity(0.08), borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            '#$t',
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: _indigo),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          if (!isMobile)
            Expanded(
              flex: 2,
              child: Text(
                pubDate,
                style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ),
          SizedBox(
            width: 112,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _iconAction(Remix.edit_line, _indigo, () async {
                  await pushGlobalScreen(widget: ArticleFormScreen(articleId: article.id));
                  controller.refreshData();
                }),
                const SizedBox(width: 6),
                _iconAction(Remix.delete_bin_line, _rose, () {
                  NotificationWidget(title: 'Delete Article', description: 'Are you sure want to delete this article?').deleteAlert(
                    context: context,
                    onConfirm: () async => await controller.deleteData(article: article, context: context),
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
}
