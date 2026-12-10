import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/ui/frontend/constants.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class FeatureModulePage extends StatefulWidget {
  final String slug;
  const FeatureModulePage({super.key, required this.slug});

  @override
  State<FeatureModulePage> createState() => _FeatureModulePageState();
}

class _FeatureModulePageState extends State<FeatureModulePage> {
  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();
  final feature = Rxn<FeatureModuleModel>();
  final firstLoading = RxBool(true);

  void getData() async {
    print('get Data');
    try {
      QuerySnapshot querySnapshot = await _dbRefs.featureModuleRef.where('slug', isEqualTo: widget.slug).limit(1).get();
      if (querySnapshot.size < 1) {
        firstLoading.value = false;
        return;
      } else {
        feature.value = FeatureModuleModel.fromFirestore(querySnapshot.docs.first);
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
          children: [
            // ── Breadcrumb ──
            _buildBreadcrumb(isDesktop),

            const SizedBox(height: 40),

            // ── Main Content (Title + Media) ──
            Obx(() {
              if (firstLoading.value) {
                return const SizedBox(height: 300, child: LoadingAnimationWidget());
              }

              if (feature.value == null) return const SizedBox();

              final module = feature.value!;

              return isDesktop ? _buildDesktopLayout(module) : _buildMobileLayout(module);
            }),

            const SizedBox(height: 80),

            // ── Benefits Title ──
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 0),
              child: Text(
                'Benefits of Our Features',
                style: bodyMedium(fontSize: isDesktop ? 40 : 32),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 40),

            // ── Staggered Grid of Features ──
            Obx(() {
              final features = feature.value?.features ?? [];
              if (features.isEmpty) return const SizedBox();

              return LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  final bool isDesktop = maxWidth >= 1024; // same breakpoint you use elsewhere
                  final bool isMobile = !isDesktop;

                  // ----- calculate column count & item width -----
                  final int columnCount = isDesktop ? 3 : 2;
                  final double spacing = kSpacing;
                  final double totalSpacing = spacing * (columnCount - 1);
                  final double itemWidth = (maxWidth - totalSpacing) / columnCount;

                  // ----- card height -----
                  double cardHeight(bool isFullWidth) => isFullWidth ? 180 : (isDesktop ? 220 : 300);

                  // ----- build children -----
                  final children = <Widget>[];

                  for (int i = 0; i < features.length; i++) {
                    final item = features[i];

                    // last-item-full-width logic (mobile only, odd total)
                    final bool isOddCount = features.length % 2 == 1;
                    final bool isLastAndOdd = isMobile && isOddCount && i == features.length - 1;
                    final bool isFullWidth = isLastAndOdd;

                    final double width = isFullWidth ? maxWidth : itemWidth;
                    final double height = cardHeight(isFullWidth);

                    children.add(
                      SizedBox(
                        width: width,
                        height: height,
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i % columnCount == columnCount - 1 ? 0 : spacing,
                            bottom: spacing,
                          ),
                          child: _buildFeatureCard(item, isDesktop),
                        ),
                      ),
                    );
                  }

                  return Wrap(
                    alignment: WrapAlignment.center,
                    runSpacing: 0, // we already add bottom padding inside SizedBox
                    children: children,
                  );
                },
              );
            }),
            const SizedBox(height: 80),
            if (feature.value?.videoTitle?.isNotEmpty ?? false) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 0),
                child: Text(
                  feature.value?.videoTitle ?? '',
                  style: bodyMedium(fontSize: isDesktop ? 40 : 32),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (feature.value?.videoDescription?.isNotEmpty ?? false) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 100 : 0),
                child: Text(
                  feature.value?.description ?? '',
                  style: body(fontSize: 18, color: Colors.black38, height: 1.8),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (feature.value?.videoUrl?.isNotEmpty ?? false)
              Obx(() {
                final url = feature.value?.videoUrl;
                if (url == null || url.isEmpty) return const SizedBox();

                final videoId = YoutubePlayerController.convertUrlToId(url) ?? '';
                if (videoId.isEmpty) return const SizedBox();

                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: YoutubePlayer(
                    controller: YoutubePlayerController.fromVideoId(
                      videoId: videoId,
                      autoPlay: false,
                      params: const YoutubePlayerParams(
                        showControls: true,
                        showFullscreenButton: true,
                        mute: false,
                        loop: false,
                      ),
                    ),
                    aspectRatio: 16 / 9,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  // ── Breadcrumb: Row (Desktop) / Column (Mobile) ──
  Widget _buildBreadcrumb(bool isDesktop) {
    return Obx(() {
      final label = feature.value?.label ?? '';

      if (isDesktop) {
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
            Text(
              label,
              style: bodySemiBold(fontSize: 16),
            ),
          ],
        );
      } else {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              splashColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onTap: () => context.go(Url.home),
              child: Text(
                AppHelper.translate('home').toTitleCase(),
                style: bodySemiBold(color: Colors.grey, fontSize: 14),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Remix.arrow_right_s_line, size: 14, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: bodySemiBold(fontSize: 14),
                ),
              ],
            ),
          ],
        );
      }
    });
  }

  // ── Desktop: Title + Desc | Image ──
  Widget _buildDesktopLayout(FeatureModuleModel module) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                module.title ?? '',
                style: bodyMedium(fontSize: 48),
              ),
              const SizedBox(height: 20),
              Text(
                module.description ?? '',
                style: body(fontSize: 18, color: Colors.black38, height: 1.8),
              ),
            ],
          ),
        ),
        const SizedBox(width: 100),
        Expanded(
          child: _buildMediaWidget(
            module.media,
            module.mediaType,
            width: double.infinity,
          ),
        ),
      ],
    );
  }

  // ── Mobile: Image → Title → Desc ──
  Widget _buildMobileLayout(FeatureModuleModel module) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: _buildMediaWidget(
            module.media,
            module.mediaType,
            width: double.infinity,
          ),
        ),
        const SizedBox(height: 30),
        Text(
          module.title ?? '',
          style: bodyMedium(fontSize: 32),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          module.description ?? '',
          style: body(fontSize: 16, color: Colors.black54, height: 1.7),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ── Reusable Media Widget (uses width) ──
  Widget _buildMediaWidget(String? url, MediaType? type, {required double width, double? borderRadius}) {
    if (url == null || url.isEmpty) return const SizedBox();

    final isSvg = type == MediaType.svg || url.toLowerCase().endsWith('.svg');

    Widget child = isSvg
        ? SvgPicture.network(
            url,
            fit: BoxFit.contain,
            width: width,
            placeholderBuilder: (_) => const LoadingAnimationWidget(),
          )
        : ImageWidget(imageUrl: url, width: width);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius ?? kBorderRadius),
      child: child,
    );
  }

  // ── Feature Card (used in StaggeredGrid) ──
  Widget _buildFeatureCard(MainFeature item, bool isDesktop) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 30 : 16),
      decoration: BoxDecoration(
        color: kGrey,
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              if (item.icon != null && item.icon!.isNotEmpty)
                _buildMediaWidget(
                  item.icon,
                  item.iconMediaType,
                  width: 30,
                  borderRadius: 0,
                ),

              const SizedBox(height: 12),

              // Title
              Text(
                item.title?.toTitleCase() ?? '',
                style: bodySemiBold(fontSize: isDesktop ? 18 : 16),
              ),
              const SizedBox(height: 8),

              // Description
              Text(
                item.description ?? '',
                style: body(fontSize: isDesktop ? 15 : 14, color: Colors.black54, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
