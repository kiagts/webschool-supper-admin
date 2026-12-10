// faq_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/faq/faq_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/text_style.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  final faq = Rxn<FAQModel>();
  final firstLoading = RxBool(true);

  @override
  void initState() {
    super.initState();
    _loadFAQ();
  }

  Future<void> _loadFAQ() async {
    try {
      faq.value = await FAQModel.fromFirestore();
    } catch (e) {
      debugPrint('Error loading FAQ: $e');
    } finally {
      firstLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBuilder.isDesktop(context);

    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height - 300,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? desktopContentPadding : kSpacing,
        vertical: isDesktop ? 60 : 30,
      ),
      child: Obx(() {
        if (firstLoading.value) {
          return const Center(child: LoadingAnimationWidget());
        }

        if (faq.value == null || (faq.value!.qaList?.isEmpty ?? true)) {
          return Center(
            child: Text(
              AppHelper.translate('no_faq_available'),
              style: body(color: Colors.grey),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Breadcrumb ──
            _buildBreadcrumb(isDesktop),
            const SizedBox(height: 40),

            // ── Title & Description ──
            if (faq.value!.title != null)
              Text(
                faq.value!.title!,
                style: bodyMedium(fontSize: 20),
              ),
            const SizedBox(height: 12),
            if (faq.value!.description != null)
              Text(
                faq.value!.description!,
                style: body(color: Colors.black54, fontSize: 16),
              ),
            const SizedBox(height: 48),

            // ── Expandable Q&A List ──
            Text(
              AppHelper.translate('frequently_asked_questions').toTitleCase(),
              style: bodyMedium(),
            ),
            const SizedBox(height: 24),

            ...faq.value!.qaList!.asMap().entries.map((entry) {
              final qa = entry.value;
              return CustomExpandableQA(
                question: qa.question ?? '',
                answer: qa.answer ?? '',
              );
            }),
          ],
        );
      }),
    );
  }

  // ── Breadcrumb ──
  Widget _buildBreadcrumb(bool isDesktop) {
    return Row(
      children: [
        InkWell(
          onTap: () => context.go(Url.home),
          child: Text(
            AppHelper.translate('home').toTitleCase(),
            style: bodySemiBold(color: Colors.grey.shade600, fontSize: 16),
          ),
        ),
        const SizedBox(width: 8),
        Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          'FAQ',
          style: bodySemiBold(fontSize: 16),
        ),
      ],
    );
  }
}

class CustomExpandableQA extends StatelessWidget {
  final String question;
  final String answer;

  const CustomExpandableQA({
    super.key,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    // Create the notifier once (not on every build)
    final ValueNotifier<bool> isExpanded = ValueNotifier<bool>(false);

    // Clean up the notifier when the widget is removed (good practice)
    return ValueListenableBuilder<bool>(
      valueListenable: isExpanded,
      builder: (context, bool expanded, child) {
        // <-- expanded is a real bool here
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: const BoxDecoration(color: Colors.white),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                collapsedBackgroundColor: Colors.grey.shade50,
                backgroundColor: Colors.grey.shade50,
                tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                expandedAlignment: Alignment.topLeft,

                // This is the correct way
                onExpansionChanged: (bool newValue) {
                  isExpanded.value = newValue;
                },

                title: Text(
                  question,
                  style: bodySemiBold(fontSize: 16),
                ),

                trailing: AnimatedRotation(
                  turns: expanded ? 0.125 : 0, // expanded is bool, not ValueNotifier
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.add, color: Colors.black54),
                ),

                children: [
                  Text(
                    answer,
                    style: body(fontSize: 15, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
