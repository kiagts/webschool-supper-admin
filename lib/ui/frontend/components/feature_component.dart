import 'package:material_ui/material_ui.dart';
import 'package:carousel_slider/carousel_slider.dart';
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

class FeatureComponent extends StatefulWidget {
  final bool isVisible;
  final List<FeatureBlockModel> featureBlocks;

  const FeatureComponent({super.key, required this.isVisible, required this.featureBlocks});

  @override
  State<FeatureComponent> createState() => _FeatureComponentState();
}

class _FeatureComponentState extends State<FeatureComponent> with TickerProviderStateMixin {
  final ValueNotifier<bool> showTitle1 = ValueNotifier(false);
  final ValueNotifier<bool> showDescription = ValueNotifier(false);
  final ValueNotifier<bool> showImage = ValueNotifier(false);

  late AnimationController _imageSlideController;
  late Animation<Offset> _imageSlide;

  late TabController _tabController;
  ScrollController? _scrollController;
  final List<String> _tabKeys = [
    'school_management',
    'teachers',
    'students_and_parents',
    'administrators',
    'department_of_education',
  ];
  final RxInt _activeTabIndex = 0.obs; // GetX reactive variable for active tab

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_handleTabChange);

    if (widget.isVisible) _startAnimations();

    _imageSlideController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));

    _imageSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(CurvedAnimation(parent: _imageSlideController, curve: Curves.easeOut));
  }

  void _handleTabChange() {
    if (_tabController.indexIsChanging) {
      _activeTabIndex.value = _tabController.index; // Update reactive variable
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
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    _scrollController?.dispose();

    _imageSlideController.dispose();
    showTitle1.dispose();
    showDescription.dispose();
    showImage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Column(
      children: widget.featureBlocks.asMap().entries.map<Widget>((sectionEntry) {
        FeatureBlockModel section = sectionEntry.value;

        return Column(
          children: [
            Container(
              padding: EdgeInsets.all(2),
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
                        height: 25,
                        padding: EdgeInsets.symmetric(vertical: 2, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(50),
                          color: kPrimaryColor,
                        ),
                        child: Text(
                          section.sectionTitle ?? '',
                          style: bodyMedium(color: Colors.white),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: kSpacing),
                        child: Text(
                          section.sectionSubtitle ?? '',
                          style: bodyMedium(color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (section.sectionDescription != null && section.sectionDescription!.isNotEmpty) SizedBox(height: kSpacing),
            if (section.sectionDescription != null && section.sectionDescription!.isNotEmpty) _buildAnimatedDescription(section.sectionDescription!, showDescription, kTextColor, TextAlign.center),
            const SizedBox(height: 40),
            // Conditional rendering based on section type
            section.sectionType == 'carousel_card' ? _buildHorizontalCardSection(section, size) : _buildFlyerSection(section, size),
            const SizedBox(height: 40), // Space between sections
          ],
        );
      }).toList(),
    );
  }

  Widget _buildFlyerSection(FeatureBlockModel section, Size size) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.zero,
      controller: _scrollController,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).canvasColor,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Obx(
          () => TabBar(
            controller: _tabController,
            isScrollable: true,
            physics: const ClampingScrollPhysics(),
            tabAlignment: TabAlignment.start,
            labelColor: Colors.black87,
            indicatorSize: TabBarIndicatorSize.label,
            unselectedLabelColor: Colors.grey.shade500,
            labelStyle: bodySemiBold(fontSize: 13),
            unselectedLabelStyle: bodyMedium(fontSize: 13),
            padding: EdgeInsets.zero,
            dividerHeight: 0,
            labelPadding: EdgeInsets.zero, // ← Remove space BETWEEN tabs
            indicatorPadding: EdgeInsets.zero, // ← Remove indicator padding
            indicator: const BoxDecoration(), // ← No default indicator
            dividerColor: Colors.transparent,
            splashBorderRadius: BorderRadius.circular(50),
            tabs: _tabKeys.asMap().entries.map((entry) {
              final int index = entry.key;
              final String key = entry.value;
              final bool isActive = _activeTabIndex.value == index;

              return Tab(
                height: 50,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: isActive ? Colors.grey.shade300 : Colors.transparent,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        {
                          'school_management': "assets/images/vector/svgexport-2.svg",
                          'teachers': "assets/images/vector/svgexport-4.svg",
                          'students_and_parents': "assets/images/vector/svgexport-5.svg",
                          'administrators': "assets/images/vector/svgexport-6.svg",
                          'department_of_education': "assets/images/vector/svgexport-8.svg",
                        }[key]!,
                        semanticsLabel: key,
                        height: 25,

                        // TINT instead of replacing the color
                      ),
                      const SizedBox(width: 8),
                      Text(AppHelper.translate(key).toTitleCase()),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalCardSection(FeatureBlockModel section, Size size) {
    final blocks = section.blocks ?? [];

    return LayoutBuilder(
      builder: (context, constraints) {
        // Total available width for the carousel
        final double containerWidth = constraints.maxWidth;

        // 👇 Define your card width and desired gap
        const double cardWidth = 220;
        const double gap = kSpacing * 2;

        // Calculate how many cards roughly fit into the container
        final double totalItemWidth = cardWidth + gap;

        // Compute viewport fraction dynamically (card size relative to container)
        final double viewportFraction = totalItemWidth / containerWidth;

        return CarouselSlider.builder(
          itemCount: blocks.length,
          itemBuilder: (context, index, realIdx) {
            final block = blocks[index];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: gap / 2, vertical: 10),
              child: SizedBox(width: cardWidth, child: _buildCard(block, size)),
            );
          },
          options: CarouselOptions(
            height: 280,
            viewportFraction: viewportFraction.clamp(0.1, 1.0), // prevent overflow
            enableInfiniteScroll: true,
            padEnds: false,
            autoPlay: true,
            enlargeCenterPage: false,
          ),
        );
      },
    );
  }

  Widget _buildCard(BlockItem block, Size size) {
    return ValueListenableBuilder<bool>(
      valueListenable: showImage,
      builder: (_, isVisible, _) => AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: const Duration(milliseconds: 1000),
        child: SlideTransition(
          position: _imageSlide,
          child: Container(
            padding: EdgeInsets.all(kSpacing),
            width: 220, // Fixed width for cards
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(kBorderRadius),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: Offset(0, 2))],
              border: block.imageStrokeWidth != null && block.imageStrokeWidth! > 0 && block.imageStrokeColor != null && block.imageStrokeColor!.isNotEmpty ? Border.all(width: block.imageStrokeWidth!, color: Color(int.parse(block.imageStrokeColor!.replaceFirst('#', '0xFF')))) : null,
            ),
            child: Column(
              children: [
                SizedBox(height: kSpacing * 1.2),
                // Image at the top
                ImageWidget(imageUrl: block.image, height: 100, width: 100, borderRadius: 80),
                SizedBox(height: kSpacing * 1.5),
                _buildAnimatedTitle(block.title ?? '', showTitle1, kPrimaryColor, TextAlign.center, fontSize: 16),
                SizedBox(height: kSpacing * 0.5),
                _buildAnimatedDescription(block.description ?? '', showDescription, kTextColor, TextAlign.center, fontSize: 13, maxLines: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget blockImage({required BlockItem block, required Size size, required bool isOdd}) =>
      _buildAnimatedImage(ResponsiveBuilder.isDesktop(context) ? size.height * 0.4 : size.width, block.image, block.imageShape, block.imageStrokeWidth, block.imageStrokeColor, isOdd ? Alignment.topRight : Alignment.topLeft);

  Widget blockDescription({required BlockItem block, required bool isOdd}) {
    return Column(
      crossAxisAlignment: ResponsiveBuilder.isDesktop(context) ? (isOdd ? CrossAxisAlignment.start : CrossAxisAlignment.end) : CrossAxisAlignment.center,
      children: [
        _buildAnimatedTitle(block.title ?? '', showTitle1, kPrimaryColor, ResponsiveBuilder.isDesktop(context) ? (isOdd ? TextAlign.start : TextAlign.end) : TextAlign.center),
        const SizedBox(height: 10),
        _buildAnimatedDescription(block.description ?? '', showDescription, kTextColor, ResponsiveBuilder.isDesktop(context) ? (isOdd ? TextAlign.start : TextAlign.end) : TextAlign.center),
      ],
    );
  }

  Widget _buildAnimatedTitle(String text, ValueNotifier<bool> isVisible, Color color, TextAlign textAlign, {double fontSize = 0}) {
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
              style: bodyBold(fontSize: fontSize > 0 ? fontSize : (ResponsiveBuilder.isDesktop(context) ? 32 : 24), color: color, height: 0.8),
              textAlign: textAlign,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSubtitle(String text, ValueNotifier<bool> isVisible, Color color, TextAlign textAlign) {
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
            style: bodyBold(fontSize: ResponsiveBuilder.isDesktop(context) ? 20 : 18, color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedDescription(String text, ValueNotifier<bool> isVisible, Color color, TextAlign textAlign, {double fontSize = 0, int maxLines = 0}) {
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
            style: bodyMedium(fontSize: fontSize > 0 ? fontSize : (ResponsiveBuilder.isDesktop(context) ? 38 : 28), color: color),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedImage(double size, String? imageUrl, String? imageShape, double? imageStrokeWidth, String? imageStrokeColor, AlignmentGeometry? alignment) {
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
                      ? size
                      : imageShape == BlockItem.imageShapeString(ImageShape.rounded)
                      ? kBorderRadius
                      : 0,
                ),
                border: imageStrokeWidth != null && imageStrokeWidth > 0 && imageStrokeColor != null && imageStrokeColor.isNotEmpty ? Border.all(width: imageStrokeWidth, color: Color(int.parse(imageStrokeColor.replaceFirst('#', '0xFF')))) : null,
              ),
              child: ImageWidget(
                imageUrl: imageUrl,
                height: ResponsiveBuilder.isDesktop(context) || imageShape == BlockItem.imageShapeString(ImageShape.circular) ? size : null,
                width: !ResponsiveBuilder.isDesktop(context) || imageShape == BlockItem.imageShapeString(ImageShape.circular) ? size : null,
                borderRadius: imageShape == BlockItem.imageShapeString(ImageShape.circular)
                    ? size
                    : imageShape == BlockItem.imageShapeString(ImageShape.rounded)
                    ? kBorderRadius
                    : 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
