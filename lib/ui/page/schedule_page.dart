import 'package:material_ui/material_ui.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

// import 'package:easy_localization/easy_localization.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:get/get.dart';
// import 'package:teraschool/controller/controllers.dart';
// import 'package:teraschool/helper/helper.dart';
// import 'package:teraschool/model/model.dart';
// import 'package:teraschool/service/service.dart';
// import 'package:teraschool/ui/component/component.dart';
// import 'package:teraschool/utility/utility.dart';
// import 'package:teraschool/widget/widget.dart';
//
// class SchedulePage extends StatefulWidget {
//   final ClassroomModel? classroom;
//   const SchedulePage({super.key, this.classroom});
//
//   @override
//   State<SchedulePage> createState() => _SchedulePageState();
// }
//
// class _SchedulePageState extends State<SchedulePage> {
//   //late ScheduleController controller;
//   UserModel? get user => Get.find<UserController>().userData.value;
//
//   @override
//   void initState() {
//     super.initState();
//     //controller = Get.put(ScheduleController(classroom: widget.classroom));
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//     //Get.delete<ScheduleController>();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     var theme = Theme.of(context);
//     return Obx(
//       () => DefaultTabController(
//         length: dayInWeek.length,
//         child: Scaffold(
//           appBar: const AppBarWidget(title: 'schedule'),
//           body: Padding(
//             padding: EdgeInsets.symmetric(horizontal: getBodyHorizonPadding(context)),
//             child: Column(
//               children: [
//                 if (user?.role == 'admin') _classroomField(),
//                 if (user?.role == 'student' || user?.role == 'parent') _classPill(),
//                 SizedBox(
//                   height: 45,
//                   child: Theme(
//                     data: theme.copyWith(colorScheme: theme.colorScheme.copyWith(surfaceContainerHighest: Colors.transparent)),
//                     child: TabBar(
//                         isScrollable: false,
//                         labelColor: Colors.white, // Color of the tab text when active
//                         unselectedLabelColor: textLightColor, // Color of the tab text when inactive
//                         indicatorSize: TabBarIndicatorSize.tab,
//                         indicator: BoxDecoration(borderRadius: BorderRadius.circular(5), color: primary),
//                         padding: const EdgeInsets.only(top: 10),
//                         labelPadding: const EdgeInsets.all(0),
//                         tabs: dayInWeek.map((day) {
//                           return Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Tab(text: day.toTitleCase()));
//                         }).toList()),
//                   ),
//                 ),
//                 // Expanded(
//                 //   child: controller.isLoading.value
//                 //       ? const Center(child: CircularProgressIndicator())
//                 //       : TabBarView(
//                 //           physics: const NeverScrollableScrollPhysics(),
//                 //           children: dayInWeek.map((day) {
//                 //             return ScheduleContent(key: Key(day), day: day, controller: controller);
//                 //           }).toList()),
//                 // ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _classroomField() => DropdownSearchFieldWidget<ClassroomModel>(
//         labelText: '${tr('classroom').toTitleCase()}*',
//         hideLabel: true,
//         hintText: tr('select_classroom').toSentenceCase(),
//         selectedValue: controller.selectedClassroom.value,
//         asyncItems: (filter) async => AcademyService.getClassroom(''),
//         itemAsString: (ClassroomModel item) => item.name ?? '',
//         onChanged: (item) {
//           controller.selectedClassroom.value = item;
//           controller.getClassSchedule();
//         },
//         compareFn: (i, s) => i.id == s.id,
//       );
//
//   Widget _classPill() => Center(
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             Container(
//               decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(10)),
//               height: 2,
//             ),
//             Container(
//               decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(10)),
//               margin: const EdgeInsets.symmetric(horizontal: 25),
//               padding: const EdgeInsets.all(5),
//               alignment: Alignment.center,
//               child: Text(controller.selectedClassroom.value?.name ?? '', style: body(color: Colors.white), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
//             ),
//           ],
//         ),
//       );
// }
