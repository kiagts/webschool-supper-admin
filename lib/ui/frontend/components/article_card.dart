import 'package:material_ui/material_ui.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/article/article_model.dart';
import 'package:teraschool/widget/custom_card_widget.dart';
import 'package:teraschool/widget/image_widget.dart';

import '../../../utility/text_style.dart';
import '../constants.dart';

class ArticleCard extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback onClick;

  const ArticleCard({
    super.key,
    required this.article,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClick,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: CustomCardWidget(
        color: Colors.white,
        borderRadius: 12,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              article.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            buildContent(article),
            if ((article.tags).where((e) => e != '' && e != ' ').isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: article.tags
                          .map(
                            (tag) => Text(
                              tag,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withOpacity(0.1),
                      border: Border.all(color: kPrimaryColor),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      AppHelper.dateFormat(timestamp: article.publishedAt, format: 'dd MMM yyyy'),
                      style: bodyMedium(fontSize: 12, color: kPrimaryColor),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildContent(ArticleModel article) {
    List<Map<String, dynamic>> images = article.body.where((e) => e['type'] == 'image').toList();
    List<String> texts = article.body.where((e) => e['type'] == 'text').map((e) => AppHelper.deltaStringToPlain(e['content'] ?? '')).toList();

    int imageCount = images.length;

    return Column(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display joined text content
        if (texts.isNotEmpty)
          Text(
            texts
                .join(' ') // Join all text blocks with space
                .replaceAll(RegExp(r'\s+'), ' ') // Replace any whitespace (\n, \t, multiple spaces) with single space
                .trim(),
            style: body(
              fontSize: 14,
              height: 1.4,
              color: Colors.black87,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        // Display images
        if (images.isNotEmpty)
          Wrap(
            children: List.generate(
              imageCount > 4 ? 4 : imageCount,
              (index) {
                bool isLastVisibleImage = index == 3 && imageCount > 4;
                return FractionallySizedBox(
                  widthFactor: imageCount == 1 ? 1 : (imageCount == 3 && index == 2 ? 1 : 0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Stack(
                      children: [
                        ImageWidget(
                          imageUrl: images[index]['content'],
                          width: double.infinity,
                          height: 180,
                          borderRadius: 10,
                        ),
                        if (isLastVisibleImage)
                          Container(
                            width: double.infinity,
                            height: 180,
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '+${imageCount - 4} more',
                                style: bodyMedium(color: Colors.white, fontSize: 14),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
