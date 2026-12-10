import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/setting/setting_controller.dart';
import 'package:teraschool/helper/api_helper.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/helper/capitalize.dart';
import 'package:teraschool/model/setting/setting_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/ui/frontend/constants.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/text_style.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  Future<void> launchLink(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(
      uri,
      mode: LaunchMode.platformDefault, // ✅ works for Web & Mobile
    )) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final SettingController settingController = Get.find<SettingController>();
    return Obx(() {
      SettingModel? setting = settingController.generalSettings.value;

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(color: footerColor),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? 100 : 20, vertical: 30),
              child: StaggeredGrid.count(
                crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 4 : 1,
                mainAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 100 : 40,
                crossAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 100 : 40,
                children: [
                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ImageWidget(imageUrl: setting?.logo, width: 80),
                        Text(setting?.name ?? '', style: bodyBold(fontSize: 16, color: Colors.black87)),
                        SizedBox(height: 20),
                        Text(setting?.address ?? '', style: body(fontSize: 14)),
                      ],
                    ),
                  ),
                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppHelper.translate('useful_links').toTitleCase(), style: bodyBold(fontSize: 16, color: Colors.black87)),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => context.go(Url.about),
                          child: Text(AppHelper.translate('about_us').toTitleCase(), style: body(fontSize: 14, color: Colors.black87)),
                        ),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => context.go(Url.article),
                          child: Text(AppHelper.translate('news_and_article').toTitleCase(), style: body(fontSize: 14, color: Colors.black87)),
                        ),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => context.go(Url.faq),
                          child: Text(AppHelper.translate('faq').toUpperCase(), style: body(fontSize: 14, color: Colors.black87)),
                        ),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => ApiHelper.launchWhatsApp(context: context, phoneNumber: setting?.phone),
                          child: Text(AppHelper.translate('contact_us').toTitleCase(), style: body(fontSize: 14, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ),
                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppHelper.translate('quick_links').toTitleCase(), style: bodyBold(fontSize: 16, color: Colors.black87)),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => context.go(Url.privacyPolicy),
                          child: Text(
                            AppHelper.translate('privacy_policy').toTitleCase(),
                            style: body(fontSize: 14, color: Colors.black87),
                          ),
                        ),
                        InkWell(
                          hoverColor: Colors.transparent,
                          splashColor: Colors.transparent,
                          onTap: () => context.go(Url.termOfUse),
                          child: Text(AppHelper.translate('term_of_use').toTitleCase(), style: body(fontSize: 14, color: Colors.black87)),
                        ),
                      ],
                    ),
                  ),
                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Column(
                      spacing: 20,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppHelper.translate('contact_information').toTitleCase(), style: bodyBold(fontSize: 16, color: Colors.black87)),
                        Row(
                          spacing: 8,
                          children: [
                            Icon(EvaIcons.phoneCall, color: kPrimaryColor, size: 20),
                            Expanded(child: Text(setting?.phone ?? '', style: body(fontSize: 14))),
                          ],
                        ),
                        Row(
                          spacing: 8,
                          children: [
                            Icon(EvaIcons.email, color: kPrimaryColor, size: 20),
                            Expanded(child: Text(setting?.email ?? '', style: body(fontSize: 14))),
                          ],
                        ),
                        Row(
                          spacing: 8,
                          children: [
                            Icon(EvaIcons.pin, color: kPrimaryColor, size: 20),
                            Expanded(child: Text(setting?.address ?? '', style: body(fontSize: 14))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.black12),
            Padding(
              padding: const EdgeInsets.all(20),
              child: StaggeredGrid.count(
                crossAxisCount: ResponsiveBuilder.isDesktop(context) ? 2 : 1,
                crossAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 30 : 20,
                mainAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 30 : 20,
                children: [
                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(setting?.footer ?? '', style: bodySemiBold(fontSize: 15)),
                    ),
                  ),

                  StaggeredGridTile.fit(
                    crossAxisCellCount: 1,
                    child: Wrap(
                      alignment: ResponsiveBuilder.isDesktop(context) ? WrapAlignment.end : WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if ((setting?.facebookUrl ?? '') != '')
                          DynamicButton(
                            backgroundColor: kPrimaryColor.withOpacity(0.2),
                            hoverColor: kPrimaryColor.withOpacity(0.3),
                            minimumSize: Size(55, 55),
                            onTap: () => launchLink(setting!.facebookUrl!),
                            builder: (isHovered) {
                              return const Icon(Remix.facebook_fill, color: kPrimaryColor, size: 24);
                            },
                          ),
                        if ((setting?.instagramUrl ?? '') != '')
                          DynamicButton(
                            backgroundColor: kPrimaryColor.withOpacity(0.2),
                            hoverColor: kPrimaryColor.withOpacity(0.3),
                            minimumSize: Size(55, 55),
                            onTap: () => launchLink(setting!.instagramUrl!),
                            builder: (isHovered) {
                              return const Icon(Remix.instagram_fill, color: kPrimaryColor, size: 24);
                            },
                          ),
                        if ((setting?.whatsappUrl ?? '') != '')
                          DynamicButton(
                            backgroundColor: kPrimaryColor.withOpacity(0.2),
                            hoverColor: kPrimaryColor.withOpacity(0.3),
                            minimumSize: Size(55, 55),
                            onTap: () => launchLink(setting!.whatsappUrl!),
                            builder: (isHovered) {
                              return const Icon(Remix.whatsapp_fill, color: kPrimaryColor, size: 24);
                            },
                          ),
                        if ((setting?.youtubeUrl ?? '') != '')
                          DynamicButton(
                            backgroundColor: kPrimaryColor.withOpacity(0.2),
                            hoverColor: kPrimaryColor.withOpacity(0.3),
                            minimumSize: Size(55, 55),
                            onTap: () => launchLink(setting!.youtubeUrl!),
                            builder: (isHovered) {
                              return const Icon(Remix.youtube_fill, color: kPrimaryColor, size: 24);
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
