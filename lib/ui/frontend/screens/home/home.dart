import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/controller/setting/setting_controller.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/ui/frontend/components/article_news_component.dart';
import 'package:teraschool/ui/frontend/components/feature_block_component.dart';
import 'package:teraschool/ui/frontend/components/statistic_counter.dart';
import 'package:teraschool/ui/frontend/components/trusted_by_country.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import 'components/jumbotron.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final totalStudents = RxInt(0);
  final totalTeachers = RxInt(0);
  final totalInstitutions = RxInt(0);
  final dbRefs = Get.find<FirestoreReferences>();
  final settingController = Get.find<SettingController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => settingController.homePageSettings.value == null
          ? SizedBox(height: MediaQuery.of(context).size.height - 200, child: const LoadingAnimationWidget())
          : Column(
              children: [
                SizedBox(height: ResponsiveBuilder.isDesktop(context) ? 70 : 40),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing),
                  child: Jumbotron(
                    bannerTitle: settingController.homePageSettings.value?['banner_title'] ?? '',
                    bannerSubtitle: settingController.homePageSettings.value?['banner_subtitle'] ?? '',
                    bannerSubtitle2: settingController.homePageSettings.value?['banner_subtitle2'] ?? '',
                    bannerImageUrl: settingController.homePageSettings.value?['banner_image'] ?? '',
                  ),
                ),

                // const SizedBox(height: 80),
                // Padding(
                //   padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing),
                //   child: Column(
                //     children: [
                //       Text(
                //         'Trusted and Supported by Reputable Partners',
                //         style: bodyMedium(color: kTextColor, fontSize: 16),
                //         textAlign: TextAlign.center,
                //       ),
                //       const SizedBox(height: 60),
                //       SingleChildScrollView(
                //         scrollDirection: Axis.horizontal,
                //         child: IntrinsicHeight(
                //           child: Row(
                //             mainAxisAlignment: MainAxisAlignment.center,
                //             children: [
                //               SvgPicture.asset("assets/images/vector/ministry.svg", semanticsLabel: 'ministry', height: 90),
                //               VerticalDivider(
                //                 endIndent: 10,
                //                 indent: 10,
                //                 color: Colors.grey.shade300,
                //               ),
                //               SvgPicture.asset("assets/images/vector/google.svg", semanticsLabel: 'ministry', height: 60),
                //             ],
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                const SizedBox(height: 60),

                Column(
                  spacing: 20,
                  children: (settingController.homePageSettings.value?['sections'] as List<dynamic>? ?? [])
                      .map(
                        (section) => FeatureBlockComponent(
                          featureBlock: FeatureBlockModel.fromMap(section as Map<String, dynamic>),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 60),
                TrustedByCountry(),
                const SizedBox(height: 20),
                StatisticCounter(),
                const SizedBox(height: 20),
                ArticleNewsComponent(),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
