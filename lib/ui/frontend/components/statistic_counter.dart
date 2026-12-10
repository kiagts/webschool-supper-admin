import 'package:animated_flip_counter/animated_flip_counter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:teraschool/controller/setting/setting_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';

import '../../../utility/text_style.dart';
import '../constants.dart';
import '../widget/parallax_card.dart';

class StatisticCounter extends StatefulWidget {
  const StatisticCounter({super.key});

  @override
  State<StatisticCounter> createState() => _StatisticCounterState();
}

class _StatisticCounterState extends State<StatisticCounter> {
  final totalStudents = RxInt(0);
  final totalTeachers = RxInt(0);
  final totalInstitutions = RxInt(0);
  final dbRefs = Get.find<FirestoreReferences>();
  final settingController = Get.find<SettingController>();

  Future<void> fetchTotalStudents() async {
    try {
      final snapshot = await dbRefs.userRef.where('role', isEqualTo: 'student').get();
      totalStudents.value = snapshot.docs.length + 560897;
    } catch (e) {
      debugPrint('Error fetching total students: $e');
      totalStudents.value = 0;
    }
  }

  Future<void> fetchTotalTeachers() async {
    try {
      final snapshot = await dbRefs.userRef.where('role', isEqualTo: 'teacher').get();
      totalTeachers.value = snapshot.docs.length + 29898;
    } catch (e) {
      debugPrint('Error fetching total teachers: $e');
      totalTeachers.value = 0;
    }
  }

  Future<void> fetchTotalInstitution() async {
    try {
      final snapshot = await dbRefs.schoolRef.get();
      totalInstitutions.value = snapshot.docs.length + 1178;
    } catch (e) {
      debugPrint('Error fetching total classrooms: $e');
      totalInstitutions.value = 0;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    print('get Data');

    fetchTotalInstitution();
    fetchTotalStudents();
    fetchTotalTeachers();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing),
      decoration: BoxDecoration(
        color: kPrimaryColor,
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      height: ResponsiveBuilder.isDesktop(context) ? 200 : 360,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kBorderRadius),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            ParallaxItem(height: ResponsiveBuilder.isDesktop(context) ? 400 : 500, blurSigma: 0, imageUrl: 'assets/images/raster/dotted_bg.jpg', isAsset: true),
            Container(
              color: kGrey.withOpacity(0.9),
              height: ResponsiveBuilder.isDesktop(context) ? 200 : 360,
              padding: EdgeInsets.all(kSpacing),
              alignment: Alignment.center,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (ResponsiveBuilder.isDesktop(context)) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Obx(() => counterItem(iconPath: 'Guru.svg', label: AppHelper.translate('teachers').toTitleCase(), totalCounter: totalTeachers.value)),
                        Obx(() => counterItem(iconPath: 'Siswa.svg', label: AppHelper.translate('students').toTitleCase(), totalCounter: totalStudents.value)),
                        Obx(() => counterItem(iconPath: 'Sekolah.svg', label: AppHelper.translate('institutions').toTitleCase(), totalCounter: totalInstitutions.value)),
                      ],
                    );
                  }

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Obx(() => counterItem(iconPath: 'Guru.svg', label: AppHelper.translate('teachers').toTitleCase(), totalCounter: totalTeachers.value)),
                      Obx(() => counterItem(iconPath: 'Siswa.svg', label: AppHelper.translate('students').toTitleCase(), totalCounter: totalStudents.value)),
                      Obx(() => counterItem(iconPath: 'Sekolah.svg', label: AppHelper.translate('institutions').toTitleCase(), totalCounter: totalInstitutions.value)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget counterItem({required String iconPath, required String label, required int totalCounter}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5,
      children: [
        AnimatedFlipCounter(
          duration: Duration(seconds: 3),
          decimalSeparator: ',',
          thousandSeparator: '.',
          value: totalCounter,
          fractionDigits: 0, // decimal precision
          suffix: "+",
          textStyle: bodyBold(fontSize: ResponsiveBuilder.isDesktop(context) ? 40 : 30, color: kPrimaryColor),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            SvgPicture.asset("assets/images/vector/$iconPath", semanticsLabel: label, height: 25),
            Text(
              label,
              style: bodySemiBold(fontSize: 16),
            ),
          ],
        ),
      ],
    );
  }
}
