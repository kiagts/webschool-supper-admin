import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/controller/setting/setting_controller.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/ui/frontend/components/feature_block_component.dart';
import 'package:teraschool/ui/frontend/components/statistic_counter.dart';
import 'package:teraschool/ui/frontend/components/trusted_by_country.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final totalStudents = RxInt(0);
  final totalTeachers = RxInt(0);
  final totalInstitutions = RxInt(0);
  final dbRefs = Get.find<FirestoreReferences>();
  final settingController = Get.find<SettingController>();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => settingController.aboutPageSettings.value == null
          ? SizedBox(height: MediaQuery.of(context).size.height - 200, child: const LoadingAnimationWidget())
          : Column(
              children: [
                SizedBox(height: ResponsiveBuilder.isDesktop(context) ? 40 : 20),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing,
                    vertical: 20,
                  ),
                  child: ImageWidget(
                    imageUrl: settingController.aboutPageSettings.value?['header_image'],
                    borderRadius: kBorderRadius,
                    width: double.infinity,
                  ),
                ),
                Column(
                  spacing: 20,
                  children: (settingController.aboutPageSettings.value?['sections'] as List<dynamic>? ?? [])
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
              ],
            ),
    );
  }
}
