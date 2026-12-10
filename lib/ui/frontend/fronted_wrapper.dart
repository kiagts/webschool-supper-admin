// fronted_wrapper.dart
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/controller/setting/setting_controller.dart';
import 'package:teraschool/controller/user_controller.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/user/user_model.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/custom_box_shadow.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/image_widget.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import '../../model/fronted/feature_module_model.dart';
import 'components/footer.dart';
import 'constants.dart';

class FrontedWrapper extends StatefulWidget {
  final Widget child;
  final GoRouterState state;

  const FrontedWrapper({super.key, required this.state, required this.child});

  @override
  State<FrontedWrapper> createState() => _FrontedWrapperState();
}

class _FrontedWrapperState extends State<FrontedWrapper> {
  final SettingController schoolSettingController = Get.find<SettingController>();
  Rxn<UserModel> user = Get.find<UserController>().userData;

  final RxBool _isLoading = false.obs;
  String? _previousPath;

  final ValueNotifier<double> _headerScroll = ValueNotifier(0.0);
  final ValueNotifier<bool> _isHeaderCollapsed = ValueNotifier(false);

  // Tiga controller tetap → super cepat & bebas crash
  final MenuController _featuresController = MenuController();
  final MenuController _articlesController = MenuController();
  final MenuController _helpController = MenuController();

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _previousPath = widget.state.uri.path;
    _scrollController = ScrollController();
    _scrollController.addListener(() {
      final offset = _scrollController.offset;
      _headerScroll.value = offset;
      final isCollapsed = offset >= 10;
      if (_isHeaderCollapsed.value != isCollapsed) {
        _isHeaderCollapsed.value = isCollapsed;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _headerScroll.dispose();
    _isHeaderCollapsed.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FrontedWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.uri.path != _previousPath) {
      // Close all menus saat ganti route
      _featuresController.close();
      _articlesController.close();
      _helpController.close();

      _isLoading.value = true;
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _isLoading.value = false;
          _previousPath = widget.state.uri.path;
        }
      });
    }
  }

  // Tutup semua menu kecuali yang sedang dipakai
  void _closeOthers(MenuController current) {
    if (current != _featuresController) _featuresController.close();
    if (current != _articlesController) _articlesController.close();
    if (current != _helpController) _helpController.close();
  }

  // REUSABLE MENU ANCHOR – SUPER CEPAT
  Widget _buildMenuAnchorWithHover({
    required MenuController controller,
    required String label,
    required bool isActiveRoute,
    required List<Widget> children,
    required double width,
  }) {
    return MenuAnchor(
      controller: controller,
      onOpen: () => _closeOthers(controller),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
      ),
      menuChildren: [
        Container(
          width: width,
          padding: const EdgeInsets.all(kSpacing),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(kBorderRadius),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: children.isNotEmpty
              ? Column(mainAxisSize: MainAxisSize.min, children: children)
              : GetX<SettingController>(
                  builder: (settingCtrl) => StaggeredGrid.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: kSpacing,
                    mainAxisSpacing: kSpacing,
                    children: settingCtrl.featureModules.asMap().entries.map((e) {
                      final module = e.value;
                      final route = '${Url.feature}/${module.slug ?? module.id}';
                      final isActive = widget.state.uri.path == route;
                      return StaggeredGridTile.extent(
                        mainAxisExtent: 120,
                        crossAxisCellCount: 1,
                        child: _buildMenuItem(
                          context: context,
                          route: route,
                          icon: (module.iconMedia ?? '').isEmpty
                              ? const SizedBox()
                              : (module.iconMediaType == MediaType.svg || module.iconMedia!.toLowerCase().endsWith('.svg'))
                              ? _buildSvgNetworkWidget(module.iconMedia!, 5)
                              : _buildImageNetworkWidget(module.iconMedia!, 5),
                          title: module.label?.toTitleCase() ?? '',
                          description: module.description?.trim() ?? 'No description',
                          isActive: isActive,
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
      builder: (context, controller, child) {
        final isOpen = controller.isOpen;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => controller.open(),
          onExit: (_) {
            Future.delayed(const Duration(milliseconds: 80), () {
              if (mounted && !controller.isOpen) controller.close();
            });
          },
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => controller.open(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: isActiveRoute ? FontWeight.bold : FontWeight.w600,
                      color: isActiveRoute ? Colors.black : Colors.black87,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.arrow_drop_down_sharp,
                      size: 18,
                      color: isActiveRoute ? Colors.black : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // MENU ITEM
  Widget _buildMenuItem({
    required BuildContext context,
    required String route,
    required Widget icon,
    required String title,
    required String description,
    required bool isActive,
  }) {
    return InkWell(
      hoverColor: Colors.transparent,
      onTap: () {
        context.go(route);
        _featuresController.close();
        _articlesController.close();
        _helpController.close();
      },
      child: Container(
        padding: const EdgeInsets.all(kSpacing),
        decoration: BoxDecoration(
          color: isActive ? kPrimaryColor.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            icon,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87, fontSize: 15),
                  ),
                  Text(
                    description,
                    style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.black54, fontSize: 13, height: 1.6),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DESKTOP LAYOUT
  Widget _buildDesktop(BuildContext context, BoxConstraints constraints) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(
        () => CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              toolbarHeight: 110,
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: _isHeaderCollapsed,
                    builder: (context, isCollapsed, child) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding - (kSpacing - (isCollapsed ? 100 : 0)) : kSpacing,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(50),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Container(color: Colors.transparent),
                                ),
                              ),
                            ),
                          ),
                          FlexibleSpaceBar(
                            background: Obx(
                              () => Container(
                                margin: EdgeInsets.symmetric(
                                  vertical: 20,
                                  horizontal: ResponsiveBuilder.isDesktop(context) ? desktopContentPadding - (kSpacing - (isCollapsed ? 100 : 0)) : kSpacing,
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: kSpacing,
                                  horizontal: isCollapsed ? kSpacing * 2 : kSpacing,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(50),
                                  boxShadow: isCollapsed ? [CustomBoxShadow(color: Colors.grey.withValues(alpha: 0.08), blurRadius: 20)] : null,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    ImageWidget(imageUrl: schoolSettingController.generalSettings.value?.logo ?? '', height: 60),
                                    const SizedBox(width: 20),

                                    // HOME
                                    TextButton(
                                      onPressed: () => context.go(Url.home),
                                      style: ButtonStyle(overlayColor: WidgetStateProperty.all(Colors.transparent)),
                                      child: Text(
                                        AppHelper.translate('home').toTitleCase(),
                                        style: TextStyle(
                                          fontWeight: widget.state.uri.path == Url.home ? FontWeight.bold : FontWeight.w600,
                                          color: widget.state.uri.path == Url.home ? Colors.black : Colors.black87,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),

                                    // FEATURES
                                    _buildMenuAnchorWithHover(
                                      controller: _featuresController,
                                      label: AppHelper.translate('features').toTitleCase(),
                                      isActiveRoute: widget.state.uri.pathSegments.isNotEmpty && '/${widget.state.uri.pathSegments[0]}' == Url.feature,
                                      width: 700,
                                      children: const [],
                                    ),

                                    // ABOUT US
                                    TextButton(
                                      onPressed: () => context.go(Url.about),
                                      style: ButtonStyle(overlayColor: WidgetStateProperty.all(Colors.transparent)),
                                      child: Text(
                                        AppHelper.translate('about_us').toTitleCase(),
                                        style: TextStyle(
                                          fontWeight: widget.state.uri.pathSegments.isNotEmpty && '/${widget.state.uri.pathSegments[0]}' == Url.about ? FontWeight.bold : FontWeight.w600,
                                          color: widget.state.uri.pathSegments.isNotEmpty && '/${widget.state.uri.pathSegments[0]}' == Url.about ? Colors.black : Colors.black87,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),

                                    // ARTICLES & BLOG
                                    _buildMenuAnchorWithHover(
                                      controller: _articlesController,
                                      label: AppHelper.translate('articles_&_blog').toTitleCase(),
                                      isActiveRoute: widget.state.uri.path == Url.article,
                                      width: 300,
                                      children: [
                                        _buildMenuItem(
                                          context: context,
                                          route: Url.article,
                                          icon: _buildSvgAssetWidget('assets/images/vector/article.svg', 5),
                                          title: AppHelper.translate('article').toTitleCase(),
                                          description: 'News and updates about our latest features',
                                          isActive: widget.state.uri.path == Url.article,
                                        ),
                                      ],
                                    ),

                                    // HELP
                                    _buildMenuAnchorWithHover(
                                      controller: _helpController,
                                      label: AppHelper.translate('help').toTitleCase(),
                                      isActiveRoute: widget.state.uri.path == Url.faq || widget.state.uri.path == Url.contact,
                                      width: 350,
                                      children: [
                                        _buildMenuItem(
                                          context: context,
                                          route: Url.faq,
                                          icon: _buildSvgAssetWidget('assets/images/vector/faq.svg', 5),
                                          title: AppHelper.translate('faq').toUpperCase(),
                                          description: 'Quick answers to common questions.',
                                          isActive: widget.state.uri.path == Url.faq,
                                        ),
                                        const SizedBox(height: kSpacing),
                                        InkWell(
                                          onTap: () => ApiHelper.launchWhatsApp(context: context, phoneNumber: schoolSettingController.generalSettings.value?.phone),
                                          child: Container(
                                            padding: const EdgeInsets.all(kSpacing),
                                            decoration: BoxDecoration(
                                              color: widget.state.uri.path == Url.contact ? kPrimaryColor.withValues(alpha: 0.1) : Colors.transparent,
                                              borderRadius: BorderRadius.circular(kBorderRadius),
                                            ),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                _buildSvgAssetWidget('assets/images/vector/phone.svg', 5),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        AppHelper.translate('contact_us').toTitleCase(),
                                                        style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.black87, fontSize: 15),
                                                      ),
                                                      Text(
                                                        'Chat with us directly on WhatsApp',
                                                        style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.black54, fontSize: 13, height: 1.6),
                                                        maxLines: 3,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    const Spacer(),

                                    // TOMBOL REGISTER SCHOOL (Tampil baik login maupun belum login)
                                    DynamicButton(
                                      backgroundColor: kPrimaryColor,
                                      hoverColor: kPrimaryColor.withValues(alpha: 0.85),
                                      minimumSize: const Size(140, 45),
                                      borderRadius: BorderRadius.circular(50),
                                      onTap: () => context.go(Url.registerSchool),
                                      builder: (isHovered) => const Text(
                                        'Register School',
                                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 14),
                                      ),
                                    ),

                                    // DASHBOARD (Hanya tampil jika user sudah login)
                                    if (user.value != null) ...[
                                      const SizedBox(width: 10),
                                      DynamicButton(
                                        backgroundColor: kPrimaryColor.withValues(alpha: 0.2),
                                        hoverColor: kPrimaryColor.withValues(alpha: 0.3),
                                        strokeColor: kPrimaryColor,
                                        minimumSize: const Size(120, 45),
                                        borderRadius: BorderRadius.circular(50),
                                        onTap: () => context.go(Url.admin),
                                        builder: (isHovered) => Text(
                                          AppHelper.translate('dashboard').toTitleCase(),
                                          style: const TextStyle(fontWeight: FontWeight.w600, color: kPrimaryColor, fontSize: 14),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // MAIN CONTENT
            if (_isLoading.value)
              const SliverFillRemaining(child: LoadingAnimationWidget())
            else
              SliverToBoxAdapter(
                child: GestureDetector(
                  onTap: () {
                    _featuresController.close();
                    _articlesController.close();
                    _helpController.close();
                  },
                  child: Transform.translate(offset: const Offset(0, -40), child: widget.child),
                ),
              ),

            const SliverToBoxAdapter(child: Footer()),
          ],
        ),
      ),
    );
  }

  // MOBILE LAYOUT
  Widget _buildMobile(BuildContext context, BoxConstraints constraints) {
    final selectedTextStyle = const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 14);
    final unselectedTextStyle = const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87, fontSize: 14);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: kPrimaryColor),
              child: Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ImageWidget(
                      imageUrl: schoolSettingController.generalSettings.value?.logo ?? '',
                      height: 60,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      schoolSettingController.generalSettings.value?.name?.toTitleCase() ?? 'School Name',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              title: Text(AppHelper.translate('home').toTitleCase(), style: widget.state.uri.path == Url.home ? selectedTextStyle : unselectedTextStyle),
              selected: widget.state.uri.path == Url.home,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              onTap: () {
                context.go(Url.home);
                Navigator.pop(context);
              },
            ),
            GetX<SettingController>(
              builder: (settingCtrl) => Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    AppHelper.translate('features').toTitleCase(),
                    style: widget.state.uri.path.startsWith(Url.feature) ? selectedTextStyle : unselectedTextStyle,
                  ),
                  initiallyExpanded: widget.state.uri.path.startsWith(Url.feature),
                  childrenPadding: const EdgeInsets.only(left: 16),
                  children: settingCtrl.featureModules.map((module) {
                    final route = '${Url.feature}/${module.slug ?? module.id}';
                    final isActive = widget.state.uri.path == route;
                    return ListTile(
                      title: Text(module.label?.toTitleCase() ?? 'Untitled', style: isActive ? selectedTextStyle : unselectedTextStyle),
                      selected: isActive,
                      contentPadding: const EdgeInsets.only(left: 32),
                      onTap: () {
                        context.go(route);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
            ListTile(
              title: Text(AppHelper.translate('about_us').toTitleCase(), style: widget.state.uri.path == Url.about ? selectedTextStyle : unselectedTextStyle),
              selected: widget.state.uri.path == Url.about,
              onTap: () {
                context.go(Url.about);
                Navigator.pop(context);
              },
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(AppHelper.translate('articles_&_blog').toTitleCase(), style: widget.state.uri.path == Url.article ? selectedTextStyle : unselectedTextStyle),
                initiallyExpanded: widget.state.uri.path == Url.article,
                children: [
                  ListTile(
                    title: Text(AppHelper.translate('article').toTitleCase(), style: widget.state.uri.path == Url.article ? selectedTextStyle : unselectedTextStyle),
                    selected: widget.state.uri.path == Url.article,
                    onTap: () {
                      context.go(Url.article);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  AppHelper.translate('help').toTitleCase(),
                  style: (widget.state.uri.path == Url.faq || widget.state.uri.path == Url.contact) ? selectedTextStyle : unselectedTextStyle,
                ),
                initiallyExpanded: widget.state.uri.path == Url.faq || widget.state.uri.path == Url.contact,
                children: [
                  ListTile(
                    title: Text(AppHelper.translate('faq').toTitleCase(), style: widget.state.uri.path == Url.faq ? selectedTextStyle : unselectedTextStyle),
                    selected: widget.state.uri.path == Url.faq,
                    onTap: () {
                      context.go(Url.faq);
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: _buildSvgAssetWidget('assets/images/vector/phone.svg', 5),
                    title: Text(
                      AppHelper.translate('contact_us').toTitleCase(),
                      style: widget.state.uri.path == Url.contact ? selectedTextStyle : unselectedTextStyle,
                    ),
                    onTap: () {
                      ApiHelper.launchWhatsApp(context: context, phoneNumber: schoolSettingController.generalSettings.value?.phone);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Obx(
        () => CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: Colors.white.withValues(alpha: 0.9),
              elevation: 0,
              toolbarHeight: 50,
              centerTitle: false,
              title: ImageWidget(
                imageUrl: schoolSettingController.generalSettings.value?.logo ?? '',
                height: 40,
              ),
              actions: [
                // TOMBOL REGISTER (Tampil selalu)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: kSpacing / 2),
                  child: DynamicButton(
                    backgroundColor: kPrimaryColor,
                    hoverColor: kPrimaryColor.withValues(alpha: 0.85),
                    minimumSize: const Size(90, 45),
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => context.go(Url.registerSchool),
                    builder: (isHovered) => const Text(
                      'Register',
                      style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                // DASHBOARD (Hanya tampil jika user sudah login)
                if (user.value != null) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: kSpacing / 2, bottom: kSpacing / 2, right: kSpacing),
                    child: DynamicButton(
                      backgroundColor: kSecondaryColor,
                      hoverColor: kSecondaryColor,
                      minimumSize: const Size(80, 45),
                      borderRadius: BorderRadius.circular(30),
                      onTap: () => context.go(Url.admin),
                      builder: (isHovered) => Text(
                        AppHelper.translate('dashboard').toTitleCase(),
                        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(width: kSpacing),
                ],
              ],
            ),
            if (_isLoading.value) const SliverFillRemaining(child: LoadingAnimationWidget()) else SliverToBoxAdapter(child: widget.child),
            const SliverToBoxAdapter(child: Footer()),
          ],
        ),
      ),
    );
  }

  // SVG / IMAGE HELPERS
  Widget _buildImageNetworkWidget(String url, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 8),
    child: ImageWidget(imageUrl: url, width: 25, height: 25),
  );

  Widget _buildSvgNetworkWidget(String url, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 8),
    child: SvgPicture.network(url, fit: BoxFit.contain, width: 25, height: 25),
  );

  Widget _buildSvgAssetWidget(String path, double? borderRadius) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius ?? 8),
    child: SvgPicture.asset(path, fit: BoxFit.contain, width: 22, height: 22),
  );

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(mobileBuilder: _buildMobile, desktopBuilder: _buildDesktop);
  }
}
