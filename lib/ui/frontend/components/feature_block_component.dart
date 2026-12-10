import 'package:material_ui/material_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/helper/capitalize.dart';
import 'package:teraschool/model/fronted/feature_block_model.dart';
import 'package:teraschool/ui/frontend/constants.dart';
import 'package:teraschool/ui/frontend/text_style.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FeatureBlockComponent extends StatefulWidget {
  final FeatureBlockModel featureBlock;

  const FeatureBlockComponent({
    super.key,
    required this.featureBlock,
  });

  @override
  State<FeatureBlockComponent> createState() => _FeatureBlockComponentState();
}

class _FeatureBlockComponentState extends State<FeatureBlockComponent> with TickerProviderStateMixin {
  // Animation flags
  final ValueNotifier<bool> showTitle1 = ValueNotifier(false);
  final ValueNotifier<bool> showDescription = ValueNotifier(false);
  final ValueNotifier<bool> showImage = ValueNotifier(false);

  late AnimationController _imageSlideController;
  late Animation<Offset> _imageSlide;

  // Tab controller – created only for featureTab
  TabController? _tabController;
  final RxInt _activeTabIndex = 0.obs;

  @override
  void initState() {
    super.initState();

    // Image slide animation (used by all sections)
    _imageSlideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _imageSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _imageSlideController, curve: Curves.easeOut));

    // Create TabController ONLY if sectionType is featureTab
    if (widget.featureBlock.sectionType == SectionType.featureTab) {
      final int tabCount = widget.featureBlock.blocks?.length ?? 0;
      _tabController = TabController(length: tabCount, vsync: this);
      _tabController!.addListener(_handleTabChange);
    }
  }

  void _handleTabChange() {
    if (_tabController != null && _tabController!.indexIsChanging) {
      _activeTabIndex.value = _tabController!.index;
    }
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    showTitle1.value = true;
    await Future.delayed(const Duration(milliseconds: 300));
    showDescription.value = true;
    await Future.delayed(const Duration(milliseconds: 300));
    showImage.value = true;
    _imageSlideController.forward();
  }

  @override
  void dispose() {
    _tabController?.removeListener(_handleTabChange);
    _tabController?.dispose();
    _imageSlideController.dispose();

    showTitle1.dispose();
    showDescription.dispose();
    showImage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.featureBlock;
    final uniqueKey = Key('feature_block_${section.id}');

    return VisibilityDetector(
      key: uniqueKey,
      onVisibilityChanged: (visibilityInfo) {
        if (visibilityInfo.visibleFraction > 0.2 && !showTitle1.value) {
          _startAnimations();
        }
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding : kSpacing, vertical: ResponsiveBuilder.isDesktop(context) ? 60 : kSpacing),
        color: section.sectionType == SectionType.flyer ? kGrey : Colors.transparent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (section.sectionType == SectionType.logoStrip) return _buildLogoStripSection(section);
            if (section.sectionType == SectionType.featureTab) return _buildFeatureTabSection(section);
            if (section.sectionType == SectionType.flyer) return _buildFlyerSection(section);
            if (section.sectionType == SectionType.cardGrid) return _buildCardGridSection(section);
            if (section.sectionType == SectionType.carouselCard) return _buildHorizontalCardSection(section: section);
            if (section.sectionType == SectionType.reviewCard) return _buildReviewCardSection(section: section);
            if (section.sectionType == SectionType.singleBlock) return _buildSingleBlockSection(section);
            return SizedBox();
          },
        ),
      ),
    );
  }

  // ──────────────────────── SECTION HEADER ────────────────────────
  Widget _buildSectionHeader(FeatureBlockModel section) {
    if (section.sectionType == SectionType.logoStrip) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? 100 : 0),
        child: Text(
          section.sectionTitle ?? '',
          style: bodyMedium(color: kTextColor, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (section.sectionType == SectionType.cardGrid || section.sectionType == SectionType.reviewCard) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: ResponsiveBuilder.isDesktop(context) ? 100 : 0),
        child: Column(
          spacing: 20,
          children: [
            if (section.sectionTitle != null && section.sectionTitle!.isNotEmpty)
              Text(
                section.sectionTitle ?? '',
                textAlign: TextAlign.center,
                style: bodySemiBold(fontSize: ResponsiveBuilder.isDesktop(context) ? 38 : 28, height: 1.1),
              ),
            if (section.sectionSubtitle != null && section.sectionSubtitle!.isNotEmpty)
              Text(
                section.sectionSubtitle ?? '',
                textAlign: TextAlign.center,
                style: body(fontSize: 16, height: 1.6, color: Colors.black54),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: kPrimaryColor.withOpacity(0.1),
            border: Border.all(color: kPrimaryColor),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 24,
                    padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: kPrimaryColor,
                    ),
                    child: Text(
                      section.sectionTitle ?? '',
                      style: bodyMedium(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: kSpacing),
                    child: Text(
                      section.sectionSubtitle ?? '',
                      style: bodyMedium(color: Colors.black54, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (section.sectionDescription != null && section.sectionDescription!.isNotEmpty) const SizedBox(height: kSpacing),
        if (section.sectionDescription != null && section.sectionDescription!.isNotEmpty && section.sectionType != SectionType.singleBlock)
          _buildAnimatedDescription(
            section.sectionDescription!,
            showDescription,
            kTextColor,
            TextAlign.center,
          ),
      ],
    );
  }

  // ──────────────────────── LOGO STRIP (from blocks) ────────────────────────
  Widget _buildLogoStripSection(FeatureBlockModel section) {
    final List<BlockItem> logos = section.blocks ?? [];

    if (logos.isEmpty) return const SizedBox.shrink();

    final List<Widget> children = [];

    for (int i = 0; i < logos.length; i++) {
      final BlockItem item = logos[i];

      final Widget logoWidget = _buildMediaView(
        mediaUrl: item.image,
        mediaType: item.imageType,
        height: 70,
        width: null,
        imageShape: item.imageShape,
      );

      children.add(logoWidget);

      if (i < logos.length - 1) {
        children.add(
          VerticalDivider(
            // endIndent: 10,
            // indent: 10,
            width: 30,
            color: kGrey,
            thickness: 1,
          ),
        );
      }
    }

    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.zero,
          child: IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  // ──────────────────────── FEATURE TAB (dynamic from blocks) ────────────────────────
  Widget _buildFeatureTabSection(FeatureBlockModel section) {
    final List<BlockItem> tabItems = section.blocks ?? [];

    if (tabItems.isEmpty || _tabController == null) {
      return const SizedBox.shrink();
    }

    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: kGrey,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: kGreyDark),
            ),
            child: Obx(
              () => TabBar(
                controller: _tabController,
                isScrollable: true,
                physics: NeverScrollableScrollPhysics(),
                tabAlignment: TabAlignment.start,
                labelColor: Colors.black87,
                indicatorSize: TabBarIndicatorSize.label,
                unselectedLabelColor: Colors.grey.shade500,
                labelStyle: bodySemiBold(fontSize: 13),
                unselectedLabelStyle: bodyMedium(fontSize: 13),
                padding: EdgeInsets.zero,
                dividerHeight: 0,
                labelPadding: EdgeInsets.zero,
                indicatorPadding: EdgeInsets.zero,
                indicator: const BoxDecoration(),
                dividerColor: Colors.transparent,
                splashBorderRadius: BorderRadius.circular(50),
                tabs: tabItems.asMap().entries.map((entry) {
                  final int index = entry.key;
                  final BlockItem block = entry.value;
                  final bool isActive = _activeTabIndex.value == index;

                  return Tab(
                    height: 50,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: isActive ? kGreyDark : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMediaView(
                            mediaUrl: block.icon,
                            mediaType: block.iconType,
                            height: 25,
                            width: 25,
                            imageShape: block.imageShape,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            (block.label ?? '').isNotEmpty ? AppHelper.translate(block.label!).toTitleCase() : '',
                            style: isActive ? bodySemiBold(fontSize: 13) : bodyMedium(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        Container(
          height: 600,
          padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 40 : 15),
          decoration: BoxDecoration(
            color: kGrey,
            border: Border.all(color: kGreyDark),
            borderRadius: BorderRadius.circular(kBorderRadius),
          ),
          child: TabBarView(
            physics: NeverScrollableScrollPhysics(),
            controller: _tabController,
            children: tabItems.asMap().entries.map((entry) {
              final int index = entry.key;
              final BlockItem block = entry.value;
              final bool isActive = _activeTabIndex.value == index;

              if (ResponsiveBuilder.isDesktop(context)) {
                return Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: _buildMediaView(
                          mediaUrl: block.image,
                          mediaType: block.imageType,
                          imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                          height: double.infinity,
                        ),
                      ),
                    ),
                    SizedBox(width: 100),
                    Expanded(
                      child: Column(
                        spacing: 20,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            block.title ?? '',
                            style: bodySemiBold(fontSize: 38, height: 1.1),
                          ),
                          Text(
                            block.description ?? '',
                            style: body(fontSize: 16, height: 1.6, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: _buildMediaView(
                        mediaUrl: block.image,
                        mediaType: block.imageType,
                        imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                        height: double.infinity,
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  Expanded(
                    child: Column(
                      spacing: 20,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          block.title ?? '',
                          style: bodySemiBold(fontSize: 22, height: 1.1),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          block.description ?? '',
                          style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ──────────────────────── FLYER SECTION ────────────────────────
  Widget _buildFlyerSection(FeatureBlockModel section) {
    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        Column(
          spacing: ResponsiveBuilder.isDesktop(context) ? 40 : 20,
          children:
              section.blocks?.asMap().entries.map<Widget>((blockEntry) {
                final BlockItem block = blockEntry.value;

                return Container(
                  height: ResponsiveBuilder.isDesktop(context) ? 600 : null,
                  padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 40 : 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: kGreyDark),
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (ResponsiveBuilder.isDesktop(context)) {
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                spacing: 20,
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(50),
                                      color: kPrimaryColor.withOpacity(0.1),
                                      border: Border.all(color: kPrimaryColor),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(50),
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        padding: EdgeInsets.zero,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          spacing: 6,
                                          children: [
                                            _buildMediaView(
                                              mediaUrl: block.icon,
                                              mediaType: block.iconType,
                                              height: 20,
                                              width: 20,
                                              imageShape: block.imageShape,
                                            ),
                                            Text(
                                              block.label ?? '',
                                              style: bodyMedium(color: Colors.black54),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    block.title ?? '',
                                    style: bodySemiBold(fontSize: 38, height: 1.1),
                                  ),
                                  Text(
                                    block.description ?? '',
                                    style: body(fontSize: 16, height: 1.6, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 100),
                            Expanded(
                              child: Center(
                                child: _buildMediaView(
                                  mediaUrl: block.image,
                                  mediaType: block.imageType,
                                  imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                                  height: double.infinity,
                                ),
                              ),
                            ),
                          ],
                        );
                      }
                      return Column(
                        spacing: 20,
                        children: [
                          Center(
                            child: _buildMediaView(
                              mediaUrl: block.image,
                              mediaType: block.imageType,
                              imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                              height: 300,
                            ),
                          ),
                          Text(
                            block.title ?? '',
                            style: bodySemiBold(fontSize: 22, height: 1.1),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            block.description ?? '',
                            style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                            textAlign: TextAlign.justify,
                          ),
                        ],
                      );
                    },
                  ),
                );
              }).toList() ??
              [],
        ),
      ],
    );
  }

  // ──────────────────────── SINGLE BLOCK SECTION ────────────────────────
  Widget _buildSingleBlockSection(FeatureBlockModel section) {
    return Column(
      spacing: 40,
      children: [
        Column(
          spacing: ResponsiveBuilder.isDesktop(context) ? 40 : 20,
          children:
              section.blocks?.asMap().entries.map<Widget>((blockEntry) {
                final BlockItem block = blockEntry.value;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (ResponsiveBuilder.isDesktop(context)) {
                      return Row(
                        spacing: 100,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (block.imagePosition == ImagePosition.left)
                            Expanded(
                              child: Center(
                                child: _buildMediaView(
                                  mediaUrl: block.image,
                                  mediaType: block.imageType,
                                  imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                                  height: 400,
                                ),
                              ),
                            ),
                          Expanded(
                            child: Column(
                              spacing: 20,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader(section),
                                Text(
                                  block.title ?? '',
                                  style: bodySemiBold(fontSize: 38, height: 1.1),
                                ),
                                Text(
                                  block.description ?? '',
                                  style: body(fontSize: 16, height: 1.6, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          if (block.imagePosition == ImagePosition.right)
                            Expanded(
                              child: Center(
                                child: _buildMediaView(
                                  mediaUrl: block.image,
                                  mediaType: block.imageType,
                                  imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                                  height: 400,
                                ),
                              ),
                            ),
                        ],
                      );
                    }
                    return Column(
                      spacing: 20,
                      children: [
                        Center(
                          child: _buildMediaView(
                            mediaUrl: block.image,
                            mediaType: block.imageType,
                            imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                            height: 300,
                          ),
                        ),
                        Text(
                          block.title ?? '',
                          style: bodySemiBold(fontSize: 22, height: 1.1),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          block.description ?? '',
                          style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    );
                  },
                );
              }).toList() ??
              [],
        ),
      ],
    );
  }

  // ──────────────────────── Card Grid SECTION ────────────────────────
  Widget _buildCardGridSection(FeatureBlockModel section) {
    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        StaggeredGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 30 : 20,
          crossAxisSpacing: ResponsiveBuilder.isDesktop(context) ? 30 : 20,
          children:
              section.blocks?.asMap().entries.map<Widget>((blockEntry) {
                final BlockItem block = blockEntry.value;

                return StaggeredGridTile.fit(
                  crossAxisCellCount: ResponsiveBuilder.isDesktop(context) ? 1 : 2,
                  child: Container(
                    height: ResponsiveBuilder.isDesktop(context) ? 400 : null,

                    decoration: BoxDecoration(
                      color: kGrey,
                      border: Border.all(color: kGreyDark),
                      borderRadius: BorderRadius.circular(kBorderRadius),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 20 : 15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 10,
                                children: [
                                  Text(
                                    block.title ?? '',
                                    style: bodySemiBold(fontSize: 22, height: 1.1),
                                  ),
                                  Text(
                                    block.description ?? '',
                                    style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: _buildMediaView(
                                mediaUrl: block.image,
                                mediaType: block.imageType,
                                imageShape: BlockItem.imageShapeString(ImageShape.rounded),
                                height: 260,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              }).toList() ??
              [],
        ),
      ],
    );
  }

  // ──────────────────────── CAROUSEL CARD SECTION ────────────────────────
  Widget _buildHorizontalCardSection({required FeatureBlockModel section}) {
    final blocks = section.blocks ?? [];

    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        LayoutBuilder(
          builder: (context, constraints) {
            double cardWidth = 220;
            const double gap = kSpacing * 2;
            final double containerWidth = constraints.maxWidth;
            final double totalItemWidth = cardWidth + gap;
            final double viewportFraction = totalItemWidth / containerWidth;

            return CarouselSlider.builder(
              itemCount: blocks.length,
              itemBuilder: (context, index, realIdx) {
                final block = blocks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: gap / 2, vertical: 10),
                  child: SizedBox(width: cardWidth, child: _buildCard(block, 220)),
                );
              },
              options: CarouselOptions(
                height: 280,
                viewportFraction: viewportFraction.clamp(0.1, 1.0),
                enableInfiniteScroll: true,
                padEnds: false,
                autoPlay: true,
                enlargeCenterPage: false,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewCardSection({required FeatureBlockModel section}) {
    final blocks = section.blocks ?? [];

    return Column(
      spacing: 40,
      children: [
        _buildSectionHeader(section),
        LayoutBuilder(
          builder: (context, constraints) {
            double cardWidth = 550;
            const double gap = kSpacing * 2;
            final double containerWidth = constraints.maxWidth;
            final double totalItemWidth = cardWidth + gap;
            final double viewportFraction = totalItemWidth / containerWidth;

            return CarouselSlider.builder(
              itemCount: blocks.length,
              itemBuilder: (context, index, realIdx) {
                final block = blocks[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: gap / 2, vertical: 10),
                  child: SizedBox(width: cardWidth, child: _buildReviewCard(block, 550)),
                );
              },
              options: CarouselOptions(
                height: ResponsiveBuilder.isDesktop(context) ? 320 : 410,
                viewportFraction: viewportFraction.clamp(0.1, 1.0),
                enableInfiniteScroll: true,
                padEnds: false,
                autoPlay: true,
                enlargeCenterPage: false,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewCard(BlockItem block, double width) {
    return ValueListenableBuilder<bool>(
      valueListenable: showImage,
      builder: (_, isVisible, _) => AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 1000),
        child: SlideTransition(
          position: _imageSlide,
          child: Container(
            //padding: EdgeInsets.all(kSpacing),
            width: width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(kBorderRadius),
              border: Border.all(color: kGreyDark),
              //boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
            ),

            child: LayoutBuilder(
              builder: (context, constraints) {
                if (ResponsiveBuilder.isDesktop(context)) {
                  return Row(
                    children: [
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: ImageWidget(
                          imageUrl: block.image,
                          width: 180,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(kSpacing),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 20,
                            children: [
                              RichText(
                                text: TextSpan(
                                  style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                                  children: [
                                    const TextSpan(
                                      text: '“ ',
                                      style: TextStyle(
                                        fontSize: 24,
                                        height: 1.6,
                                        fontWeight: FontWeight.w300,
                                        color: kPrimaryColor,
                                      ),
                                    ),
                                    TextSpan(text: block.description ?? ''),
                                    const TextSpan(
                                      text: ' ”',
                                      style: TextStyle(
                                        fontSize: 24,
                                        height: 1,
                                        fontWeight: FontWeight.w300,
                                        color: kPrimaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Text(
                                block.title ?? '',
                                style: bodySemiBold(fontSize: 14, height: 1.1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(kSpacing),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 20,
                        children: [
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: body(fontSize: 14, height: 1.6, color: Colors.black54),
                              children: [
                                const TextSpan(
                                  text: '“ ',
                                  style: TextStyle(
                                    fontSize: 24,
                                    height: 1.6,
                                    fontWeight: FontWeight.w300,
                                    color: kPrimaryColor,
                                  ),
                                ),
                                TextSpan(text: block.description ?? ''),
                                const TextSpan(
                                  text: ' ”',
                                  style: TextStyle(
                                    fontSize: 24,
                                    height: 1,
                                    fontWeight: FontWeight.w300,
                                    color: kPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            block.title ?? '',
                            textAlign: TextAlign.center,
                            style: bodySemiBold(fontSize: 14, height: 1.1),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: ImageWidget(
                        imageUrl: block.image,
                        height: 150,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────── CARD WIDGET ────────────────────────
  Widget _buildCard(BlockItem block, double width) {
    return ValueListenableBuilder<bool>(
      valueListenable: showImage,
      builder: (_, isVisible, _) => AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 1000),
        child: SlideTransition(
          position: _imageSlide,
          child: Container(
            padding: EdgeInsets.all(kSpacing),
            width: width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(kBorderRadius),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                const SizedBox(height: kSpacing * 1.2),
                ImageWidget(
                  imageUrl: block.image,
                  height: 100,
                  width: 100,
                  borderRadius: 80,
                ),
                const SizedBox(height: kSpacing * 1.5),
                _buildAnimatedTitle(block.title ?? '', showTitle1, kPrimaryColor, TextAlign.center, fontSize: 16),
                const SizedBox(height: kSpacing * 0.5),
                _buildAnimatedDescription(block.description ?? '', showDescription, kTextColor, TextAlign.center, fontSize: 13, maxLines: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────── IMAGE HELPERS ────────────────────────
  Widget blockImage({
    required BlockItem block,
    required Size size,
    required bool isOdd,
  }) {
    final double imageHeight = ResponsiveBuilder.isDesktop(context) ? size.height * 0.4 : size.width * 0.7;
    final double imageWidth = ResponsiveBuilder.isDesktop(context) ? size.width * 0.35 : size.width;

    return _buildAnimatedImage(
      height: imageHeight,
      width: imageWidth,
      imageUrl: block.image,
      imageShape: block.imageShape,
      imageStrokeWidth: block.imageStrokeWidth,
      imageStrokeColor: block.imageStrokeColor,
      alignment: isOdd ? Alignment.topRight : Alignment.topLeft,
      mediaType: block.imageType,
    );
  }

  // ──────────────────────── ANIMATED TEXT ────────────────────────
  Widget _buildAnimatedTitle(
    String text,
    ValueNotifier<bool> isVisible,
    Color color,
    TextAlign textAlign, {
    double fontSize = 0,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: isVisible,
      builder: (_, visible, _) {
        return AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 700),
          child: AnimatedSlide(
            offset: visible ? Offset.zero : const Offset(0, 0.5),
            duration: const Duration(milliseconds: 700),
            child: Text(
              text,
              style: bodyBold(
                fontSize: fontSize > 0 ? fontSize : (ResponsiveBuilder.isDesktop(context) ? 32 : 24),
                color: color,
                height: 0.8,
              ),
              textAlign: textAlign,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedDescription(
    String text,
    ValueNotifier<bool> isVisible,
    Color color,
    TextAlign textAlign, {
    double fontSize = 0,
    int maxLines = 0,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: isVisible,
      builder: (_, visible, _) => AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 800),
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, 0.5),
          duration: const Duration(milliseconds: 800),
          child: Text(
            text,
            textAlign: textAlign,
            maxLines: maxLines > 0 ? maxLines : null,
            overflow: maxLines > 0 ? TextOverflow.ellipsis : null,
            style: bodyMedium(
              fontSize: fontSize > 0 ? fontSize : (ResponsiveBuilder.isDesktop(context) ? 38 : 28),
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────── ANIMATED IMAGE (flexible) ────────────────────────
  Widget _buildAnimatedImage({
    double? height,
    double? width,
    String? imageUrl,
    String? imageShape,
    double? imageStrokeWidth,
    String? imageStrokeColor,
    AlignmentGeometry? alignment,
    MediaType? mediaType,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: showImage,
      builder: (_, isVisible, _) => AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 1000),
        child: SlideTransition(
          position: _imageSlide,
          child: Align(
            alignment: alignment ?? Alignment.topRight,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  imageShape == BlockItem.imageShapeString(ImageShape.circular)
                      ? (height ?? width ?? 0)
                      : imageShape == BlockItem.imageShapeString(ImageShape.rounded)
                      ? kBorderRadius
                      : 0,
                ),
                border: imageStrokeWidth != null && imageStrokeWidth > 0 && imageStrokeColor != null && imageStrokeColor.isNotEmpty
                    ? Border.all(
                        width: imageStrokeWidth,
                        color: Color(int.parse(imageStrokeColor.replaceFirst('#', '0xFF'))),
                      )
                    : null,
              ),
              child: _buildMediaView(
                mediaUrl: imageUrl,
                mediaType: mediaType,
                height: height,
                width: width,
                imageShape: imageShape,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ──────────────────────── MEDIA VIEW (SVG + Raster) ────────────────────────
  Widget _buildMediaView({
    String? mediaUrl,
    MediaType? mediaType,
    double? height,
    double? width,
    String? imageShape,
  }) {
    final double borderRadiusValue = imageShape == BlockItem.imageShapeString(ImageShape.circular)
        ? (height ?? width ?? 0)
        : imageShape == BlockItem.imageShapeString(ImageShape.rounded)
        ? kBorderRadius
        : 0;

    final borderRadius = BorderRadius.circular(borderRadiusValue);

    if (mediaType == MediaType.svg) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: SvgPicture.network(
          mediaUrl ?? '',
          height: height,
          width: width,
          fit: BoxFit.contain,
          placeholderBuilder: (_) => const SizedBox.shrink(),
        ),
      );
    }

    return ImageWidget(
      imageUrl: mediaUrl,
      height: height,
      width: width,
      borderRadius: borderRadiusValue,
    );
  }
}
