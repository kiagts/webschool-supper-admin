import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/article/article_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/custom_content_widget.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

class ArticleDetailPage extends StatefulWidget {
  final String? id;
  const ArticleDetailPage({super.key, this.id});

  @override
  State<ArticleDetailPage> createState() => _ArticleDetailPageState();
}

class _ArticleDetailPageState extends State<ArticleDetailPage> {
  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();
  final article = Rxn<ArticleModel>();
  final firstLoading = RxBool(true);

  void getData() async {
    if ((widget.id ?? '') == '') return;

    try {
      DocumentSnapshot documentSnapshot = await _dbRefs.articlesRef.doc(widget.id).get();
      if (!documentSnapshot.exists) {
        firstLoading.value = false;
        return;
      } else {
        article.value = ArticleModel.fromFirestore(documentSnapshot);
        firstLoading.value = false;
        return;
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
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
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Breadcrumb ──
            _buildBreadcrumb(isDesktop),
            const SizedBox(height: 40),
            if (firstLoading.value) ...[
              SizedBox(height: 400, child: LoadingAnimationWidget()),
            ] else if (article.value != null) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 150 : 0),
                child: Column(
                  spacing: 15,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(article.value?.title ?? '', style: bodySemiBold(fontSize: isDesktop ? 28 : 18)),
                    Text(
                      AppHelper.dateFormat(timestamp: article.value!.publishedAt, format: 'dd MMMM yyyy'),
                      style: bodyMedium(fontSize: 15, color: Colors.black38),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 20,
                      children: article.value!.body.map((body) {
                        return CustomContentWidget(data: body);
                      }).toList(),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: article.value!.tags
                          .map(
                            (tag) => Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                color: Colors.grey.shade50,
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Text(
                                tag.toTitleCase(),
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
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
        InkWell(
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () => context.go(Url.article),
          child: Text(
            AppHelper.translate('articles').toTitleCase(),
            style: bodySemiBold(color: Colors.grey, fontSize: 16),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Flexible(
          child: Obx(
            () => Text(
              article.value?.title ?? '',
              style: bodySemiBold(fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
