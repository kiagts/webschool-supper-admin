// main_page.dart
import 'dart:ui'; // Ditambahkan untuk efek BackdropFilter (Glassmorphism)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/controller/navigation_controller.dart';
import 'package:teraschool/language/language_bottomsheet.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/service/firebase_messaging_service.dart';
import 'package:teraschool/service/service.dart';
import 'package:teraschool/ui/component/component.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/widget.dart';

import '../../language/language.dart';
import '../../reference/firebase_reference.dart';

class MainPage extends StatefulWidget {
  final Widget child;
  final GoRouterState state;

  const MainPage({
    super.key,
    required this.child,
    required this.state,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final SettingController settingController = Get.find<SettingController>();
  final dbRefs = FirestoreReferences.instance;
  final _navController = Get.put(NavigationController());
  final _userController = Get.find<UserController>();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // Futuristic Color Palette
  final Color _primarySoft = const Color(0xFF5B8DEF);

  UserModel? get _user => _userController.userData.value;
  bool _isResumed = true;
  bool _isInactive = false;
  bool _isDetached = false;
  final bool _showProfileDialog = false;
  final Widget? _profileDialog = null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeData();
  }

  @override
  void dispose() {
    Get.delete<NavigationController>();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _initializeData() async {
    if (!mounted) return;
    FirebaseMessagingService().initialize(context);
    LocalNotificationService().configureSelectNotificationSubject(context);
    LocalNotificationService.getBackgroundNotification(context);
  }

  void _toggleDrawer() {
    if (!_scaffoldKey.currentState!.hasDrawer) return;
    final isOpen = _scaffoldKey.currentState!.isDrawerOpen;
    isOpen ? _scaffoldKey.currentState!.closeDrawer() : _scaffoldKey.currentState!.openDrawer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    _updateAppState(state);
    _updateUserStatus();
  }

  void _updateAppState(AppLifecycleState state) {
    _isResumed = state == AppLifecycleState.resumed;
    _isInactive = [AppLifecycleState.paused, AppLifecycleState.inactive, AppLifecycleState.hidden].contains(state);
    _isDetached = state == AppLifecycleState.detached;
  }

  bool _wasInactive = false;
  bool _wasDetached = false;

  void _updateUserStatus() {
    final userId = _userController.userData.value?.id;
    if (userId == null) return;
    final updateData = {'online': _isResumed, 'last_activity': FieldValue.serverTimestamp()};
    if (_isResumed || (_isInactive && !_wasInactive) || (_isDetached && !_wasDetached)) {
      dbRefs.userRef.doc(userId).set(updateData, SetOptions(merge: true));
    }
    _wasInactive = _isInactive;
    _wasDetached = _isDetached;
  }

  @override
  Widget build(BuildContext context) {
    final pathUrl = widget.state.fullPath ?? '/';
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: true, // Membiarkan body menembus AppBar agar efek blur terlihat
        drawer: _buildDrawer(context, pathUrl),
        appBar: _buildAppBar(context),
        backgroundColor: const Color(0xFFF4F7FC), // Background dasar aplikasi
        body: Stack(
          children: [
            // Margin top ditambahkan agar body tidak tertutup AppBar secara utuh
            Padding(
              padding: EdgeInsets.only(top: Responsive.isDesktop(context) ? 60 : 100),
              child: _buildBody(context, pathUrl),
            ),
            if (_showProfileDialog && _profileDialog != null)
              Positioned.fill(
                child: WillPopScope(
                  onWillPop: () async => false,
                  child: _profileDialog,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget? _buildDrawer(BuildContext context, String pathUrl) {
    return Responsive.isMobile(context) ? SideBar(fullPath: pathUrl, changeDrawer: _toggleDrawer) : null;
  }

  // === WIDGET: SOFT ICON BUTTON ===
  Widget _buildSoftIconButton({required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6), // Transparan halus
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [BoxShadow(color: _primarySoft.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Icon(icon, color: _primarySoft, size: 20),
        ),
      ),
    );
  }

  // === WIDGET: FUTURISTIC APPBAR ===
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final textLogoUrl = settingController.generalSettings.value?.textLogo;
    return AppBar(
      leading: Responsive.isMobile(context)
          ? Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: _buildSoftIconButton(icon: Remix.menu_2_line, tooltip: 'Menu', onTap: _toggleDrawer),
            )
          : null,
      title: SizedBox(
        height: 32,
        child: ImageNetworkWidget(imageUrl: textLogoUrl ?? ''),
      ),
      // Glassmorphism Effect
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.white.withValues(alpha: 0.75), // Kaca putih transparan
          ),
        ),
      ),
      actions: [
        _buildSoftIconButton(icon: Remix.global_line, tooltip: 'Website', onTap: () => context.go(Url.home)),
        _buildSoftIconButton(icon: Remix.notification_3_line, tooltip: 'Notifications', onTap: () {}),
        Padding(
          padding: const EdgeInsets.only(left: 8, right: 20),
          child: _buildProfileAvatar(),
        ),
      ],
      titleSpacing: Responsive.isDesktop(context) ? 20 : 10,
      leadingWidth: Responsive.isMobile(context) ? 60 : 0,
      backgroundColor: Colors.transparent, // Warna diatur di flexibleSpace
      elevation: 0,
      scrolledUnderElevation: 0,
    );
  }

  // === WIDGET: FUTURISTIC PROFILE CAPSULE ===
  Widget _buildProfileAvatar() {
    return PopupMenuButton<int>(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // Popup lebih melengkung
      offset: const Offset(0, 50),
      elevation: 4,
      shadowColor: _primarySoft.withValues(alpha: 0.2),
      onSelected: (value) {
        if (value == 2) {
          _showLanguageSelection(context);
        } else if (value == 3) {
          _showLogoutDialog();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<int>(
          value: 1,
          child: SizedBox(
            width: 180,
            child: Row(
              children: [
                Icon(Remix.user_smile_line, size: 20, color: _primarySoft),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(_userController.userData.value?.name ?? '', style: bodyBold(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<int>(
          value: 2,
          child: SizedBox(
            width: 180,
            child: Row(
              children: [
                Icon(Remix.translate_2, size: 20, color: Colors.grey.shade600),
                const SizedBox(width: 12),
                Text(
                  Language.languageList().firstWhere((element) => Locale(element.languageCode) == context.locale).name,
                  style: body(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        PopupMenuItem<int>(
          value: 3,
          child: SizedBox(
            width: 180,
            child: Row(
              children: [
                const Icon(Remix.logout_box_r_line, size: 20, color: Color(0xFFE56A63)), // Soft Red
                const SizedBox(width: 12),
                Text(tr('logout'), style: bodyBold(color: const Color(0xFFE56A63), fontSize: 13)),
              ],
            ),
          ),
        ),
      ],
      // Desain Kapsul Interaktif
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: _primarySoft.withValues(alpha: 0.15),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  width: 30,
                  height: 30,
                  child: _user?.image?.isEmpty ?? true
                      ? Container(
                          color: const Color(0xFFF0F4FF),
                          child: Icon(Remix.user_5_line, color: _primarySoft, size: 16),
                        )
                      : ImageNetworkWidget(imageUrl: _user!.image!),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Remix.arrow_down_s_line, size: 16, color: Colors.grey.shade400),
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => const LanguageBottomSheet(),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(tr('logout_title'), style: bodyBold(fontSize: 16)),
        content: Text(tr('logout_message'), style: body(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('cancel'), style: bodyBold(color: Colors.grey.shade500)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE56A63), // Soft Red
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            onPressed: () {
              Navigator.pop(context);
              _userController.logOut();
            },
            child: Text(tr('yes'), style: bodyBold(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, String pathUrl) {
    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!Responsive.isMobile(context)) SideBar(fullPath: pathUrl, changeDrawer: _toggleDrawer),
          Expanded(
            child: _navController.switchingPage.value ? Center(child: CircularProgressIndicator(color: _primarySoft)) : widget.child,
          ),
        ],
      ),
    );
  }
}
