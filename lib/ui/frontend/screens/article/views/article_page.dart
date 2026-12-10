import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/ui/frontend/constants.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../../../components/article_card.dart';
import '../controllers/article_controller.dart';

class ArticlePage extends StatefulWidget {
  const ArticlePage({super.key});

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  late ArticleController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ArticleController(context: context));
  }

  @override
  void dispose() {
    Get.delete<ArticleController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBuilder.isDesktop(context);
    final isMobile = !isDesktop;

    return Container(
      constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 300),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? desktopContentPadding : kSpacing,
        vertical: isDesktop ? 50 : 20,
      ),

      child: Column(
        children: [
          // ── Breadcrumb ──
          _buildBreadcrumb(isDesktop),
          SizedBox(height: 20),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 600),
            child: TextField(
              controller: controller.searchController,
              style: AppDecoration.inputTextStyle(context),
              decoration: AppDecoration.customInputDecoration(
                context,
                hintText: AppHelper.translate('search').toTitleCase(),
                borderRadius: 50,
                suffixIcon: Icon(
                  RemixIcons.search_2_line,
                  color: Colors.black54,
                ),
              ),
            ),
          ),
          SizedBox(height: 40),
          Obx(() {
            if (controller.firstLoading.value) {
              return const SizedBox(
                height: 400,
                child: LoadingAnimationWidget(),
              );
            }

            if (controller.visibleItems.isEmpty) {
              return Center(
                child: Text(
                  AppHelper.translate('no_articles_found'),
                  style: bodyMedium(color: Colors.grey),
                ),
              );
            }

            return Column(
              children: [
                StaggeredGrid.count(
                  crossAxisCount: _crossAxisCount(context),
                  mainAxisSpacing: kSpacing,
                  crossAxisSpacing: kSpacing,
                  children: controller.visibleItems.map((article) {
                    return ArticleCard(
                      article: article,
                      onClick: () => context.go('${Url.article}/${article.id}'),
                    );
                  }).toList(),
                ),

                // ── Load More Button ──
                if (controller.hasMore.value)
                  Padding(
                    padding: const EdgeInsets.only(top: 40, bottom: 20),
                    child: DynamicButton(
                      onTap: controller.loadMore,

                      minimumSize: Size(100, 46),
                      borderRadius: BorderRadius.circular(25),
                      backgroundColor: kPrimaryColor.withOpacity(0.1),
                      hoverColor: kPrimaryColor.withOpacity(0.2),
                      strokeColor: kPrimaryColor.withOpacity(0.8),
                      builder: (isHovered) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 10,
                          children: [
                            const Icon(RemixIcons.add_line, color: kPrimaryColor),
                            Text(AppHelper.translate('load_more').toTitleCase(), style: bodyMedium(color: kPrimaryColor)),
                          ],
                        );
                      },
                      isLoading: controller.isLoadingMore.value,
                      loadingColor: kPrimaryColor,
                    ),
                  ),

                const SizedBox(height: 40),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ── Breadcrumb: Row (Desktop) / Column (Mobile) ──
  Widget _buildBreadcrumb(bool isDesktop) {
    return Row(
      children: [
        InkWell(
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () => context.go(Url.home),
          child: Text(
            AppHelper.translate('home').toTitleCase(),
            style: bodySemiBold(color: Colors.grey, fontSize: 16),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          AppHelper.translate('articles').toTitleCase(),
          style: bodySemiBold(fontSize: 16),
        ),
      ],
    );
  }

  int _crossAxisCount(BuildContext ctx) {
    final width = MediaQuery.of(ctx).size.width;
    return width >= 1400
        ? 3
        : width >= 100
        ? 2
        : 1;
  }
}
