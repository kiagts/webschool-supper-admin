// import 'package:easy_localization/easy_localization.dart';
// import 'package:eva_icons_flutter/eva_icons_flutter.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:get/get.dart';
// import 'package:teraschool/helper/app_helper.dart';
// import 'package:teraschool/utility/app_decoration.dart';
// import 'package:teraschool/widget/dynamic_button.dart';
// import 'package:trina_grid/trina_grid.dart';
// import 'package:remixicon_updated/remixicon_updated.dart';
// import 'package:teraschool/controller/controllers.dart';
// import 'package:teraschool/controller/school/school_users_controller.dart';
// import 'package:teraschool/helper/capitalize.dart';
// import 'package:teraschool/model/model.dart';
// import 'package:teraschool/model/school/school_model.dart';
// import 'package:teraschool/routes/go_routes_config.dart';
// import 'package:teraschool/utility/utility.dart';
// import 'package:teraschool/widget/widget.dart';
//
// import 'school_user_form_page.dart';
//
// class SchoolUserListContent extends StatefulWidget {
//   final String filter;
//   final SchoolModel school;
//   const SchoolUserListContent({super.key, required this.filter, required this.school});
//
//   @override
//   State<SchoolUserListContent> createState() => _SchoolUserListContentState();
// }
//
// class _SchoolUserListContentState extends State<SchoolUserListContent> {
//   late SchoolUserListController controller;
//   Rxn<UserModel> user = Get.find<UserController>().userData;
//
//   @override
//   void initState() {
//     super.initState();
//     controller = Get.put(
//       SchoolUserListController(filter: widget.filter, context: context, school: widget.school),
//       tag: widget.filter,
//     );
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//     Get.delete<SchoolUserListController>(tag: widget.filter);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Obx(
//       () => Scaffold(
//         backgroundColor: white,
//         body: Padding(
//           padding: const EdgeInsets.all(10),
//           child: Column(
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   SizedBox(
//                     width: 240,
//                     height: 40,
//                     child: TextField(
//                       controller: controller.searchText,
//                       decoration: AppDecoration.customInputDecoration(
//                         context,
//                         borderRadius: 50,
//                         hintText: AppHelper.translate('search').toTitleCase(),
//                         prefixIcon: const Icon(
//                           EvaIcons.searchOutline,
//                           color: Colors.black12,
//                         ),
//                       ),
//                       style: AppDecoration.inputTextStyle(context),
//                     ),
//                   ),
//                   // Expanded(
//                   //   flex: 2,
//                   //   child: OutlineInputWidget(
//                   //     hasLabel: false,
//                   //     textEditingController: controller.searchText,
//                   //     inputColor: bgColor,
//                   //     hintText: tr('search_here').toSentenceCase(),
//                   //     prefixIcon: const Icon(Remix.search_2_line),
//                   //     textInputAction: TextInputAction.search,
//                   //     onFieldSubmitted: (value) => controller.refreshData(),
//                   //   ),
//                   // ),
//                   // const SizedBox(width: 10),
//                   // Expanded(
//                   //   flex: 1,
//                   //   child: DropdownButtonFormField<UserStatus>(
//                   //     decoration: InputDecoration(
//                   //       hintText: tr('status').toTitleCase(),
//                   //       hintStyle: body(color: textLightColor),
//                   //       border: const OutlineInputBorder(),
//                   //       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//                   //       filled: true,
//                   //       fillColor: bgColor,
//                   //     ),
//                   //     value: controller.selectedStatus.value,
//                   //     items: [
//                   //       DropdownMenuItem<UserStatus>(value: null, child: Text(tr('all').toTitleCase())),
//                   //       ...UserStatus.values.map((status) {
//                   //         return DropdownMenuItem<UserStatus>(
//                   //           value: status,
//                   //           child: Text(UserModel.userStatusString(status)?.toTitleCase() ?? status.toString()),
//                   //         );
//                   //       }),
//                   //     ],
//                   //     onChanged: (value) {
//                   //       controller.selectedStatus.value = value;
//                   //       controller.refreshData();
//                   //     },
//                   //   ),
//                   // ),
//                   // const SizedBox(width: 10),
//                   DynamicButton(
//                     backgroundColor: primary,
//                     hoverColor: primary.withOpacity(0.8),
//                     onTap: () async {
//                       await pushScreen(
//                         context: context,
//                         widget: SchoolUserFormPage(school: widget.school),
//                       );
//                       controller.refreshData();
//                     },
//                     builder: (isHovered) {
//                       return Row(
//                         spacing: 2,
//                         children: [
//                           const Icon(EvaIcons.plus, color: Colors.white),
//                           Text(
//                             AppHelper.translate('new').toTitleCase(),
//                             style: bodyMedium(color: Colors.white),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Expanded(
//                 child: TrinaGrid(
//                   mode: TrinaGridMode.readOnly,
//                   columns: controller.columns,
//
//                   rows: [],
//                   onLoaded: (TrinaGridOnLoadedEvent event) {
//                     controller.stateManager.value = event.stateManager;
//                     controller.getData();
//                   },
//                   onChanged: (TrinaGridOnChangedEvent event) {},
//                   configuration: TrinaGridConfiguration(
//                     style: TrinaGridStyleConfig(
//                       gridBorderColor: Colors.grey.shade300,
//                       activatedBorderColor: primary,
//                       activatedColor: primary.withOpacity(0.1),
//                       rowHeight: 45,
//                     ),
//                     columnSize: TrinaGridColumnSizeConfig(
//                       autoSizeMode: Responsive.isMobile(context) ? TrinaAutoSizeMode.none : TrinaAutoSizeMode.scale,
//                     ),
//                     enterKeyAction: TrinaGridEnterKeyAction.none,
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.only(top: 10),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       tr(
//                         'showing_entries',
//                         args: [
//                           ((controller.currentPage.value - 1) * controller.pageSize + 1).toString(),
//                           (controller.currentPage.value * controller.pageSize).clamp(0, controller.totalItems.value).toString(),
//                           controller.totalItems.value.toString(),
//                         ],
//                       ),
//                     ),
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Remix.arrow_left_s_line),
//                           onPressed: controller.currentPage.value > 1 ? () => controller.previousPage() : null,
//                         ),
//                         Text('${controller.currentPage.value}'),
//                         IconButton(
//                           icon: const Icon(Remix.arrow_right_s_line),
//                           onPressed: controller.hasMorePages.value ? () => controller.nextPage() : null,
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
