import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/service/service.dart';
import 'package:url_strategy/url_strategy.dart';

import 'language/language.dart';
import 'utility/app_theme.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    print('Handling a background message ${message.messageId}');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  LocalNotificationService.initialize();
  GoRouter.optionURLReflectsImperativeAPIs = true;

  ///Notification
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  setPathUrlStrategy();
  Get.put(FirestoreReferences(), permanent: true);

  SettingController setting = Get.put(SettingController(), permanent: true);
  await setting.initData();

  UserController userController = Get.put(UserController(), permanent: true);
  await userController.initData();
  EasyLocalization.logger.enableBuildModes = [];

  runApp(
    EasyLocalization(
      supportedLocales: Language.supportedLocales(),
      saveLocale: true,
      path: 'assets/languages',
      useFallbackTranslations: true,
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
    // DevicePreview(
    //   enabled: !kReleaseMode,
    //   builder: (context) => EasyLocalization(
    //     supportedLocales: Language.supportedLocales(),
    //     saveLocale: true,
    //     path: 'assets/languages',
    //     useFallbackTranslations: true,
    //     fallbackLocale: const Locale('en'),
    //     child: const MyApp(),
    //   ),
    // ),
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    rebuildAllChildren(context);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [FlutterQuillLocalizations.delegate, ...context.localizationDelegates],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.light,
      routerConfig: AppNavigation.router,
    );
  }

  void rebuildAllChildren(BuildContext context) {
    void rebuild(Element el) {
      el.markNeedsBuild();
      el.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }
}
