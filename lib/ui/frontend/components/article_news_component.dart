import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/helper/capitalize.dart';
import 'package:teraschool/model/article/article_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/dynamic_button.dart';

import 'article_card.dart';

class ArticleNewsComponent extends StatefulWidget {
  const ArticleNewsComponent({super.key});

  @override
  State<ArticleNewsComponent> createState() => _ArticleNewsComponentState();
}

class _ArticleNewsComponentState extends State<ArticleNewsComponent> {
  final dbRefs = Get.find<FirestoreReferences>();
  final articles = RxList<ArticleModel>();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getArticles();
  }

  void getArticles() async {
    QuerySnapshot querySnapshot = await dbRefs.articlesRef.orderBy('published_at', descending: true).limit(6).get();
    final List<ArticleModel> fetched = querySnapshot.docs.map((doc) => ArticleModel.fromFirestore(doc)).toList();
    articles.assignAll(fetched);
  }

  int _crossAxisCount(BuildContext ctx) {
    final width = MediaQuery.of(ctx).size.width;
    return width >= 1400
        ? 3
        : width >= 1000
        ? 2
        : 1;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing, vertical: ResponsiveBuilder.isDesktop(context) ? 60 : 20),
      child: Column(
        spacing: 20,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppHelper.translate('Article_and_News'), style: bodySemiBold(fontSize: ResponsiveBuilder.isDesktop(context) ? 38 : 24)),
                    Text('Get the latest news and articles from Media Sekolah that will inspire and support your school\'s digital transformation!', style: body(fontSize: 15, color: Colors.black54)),
                  ],
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topRight,
                  child: DynamicButton(
                    minimumSize: Size(120, 50),
                    backgroundColor: Colors.white,
                    strokeColor: Colors.grey.shade100,
                    onTap: () => context.go(Url.article),
                    builder: (isHovered) {
                      return Row(
                        spacing: 8,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(AppHelper.translate('show_all').toTitleCase(), style: bodyMedium(fontSize: 15, color: Colors.black87)),
                          Icon(Icons.arrow_forward_rounded, color: Colors.black87),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          Obx(
            () => StaggeredGrid.count(
              crossAxisCount: _crossAxisCount(context),
              mainAxisSpacing: kSpacing,
              crossAxisSpacing: kSpacing,

              children: articles.map((article) {
                return ArticleCard(article: article, onClick: () => context.go('${Url.article}/${article.id}'));
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
