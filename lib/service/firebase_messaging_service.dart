import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/service/service.dart';

class FirebaseMessagingService {
  // late AndroidNotificationChannel channel;
  // late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  void initialize(BuildContext context) {
    requestPermission();
    loadFCM();
    listenFCM(context);
  }

  void requestPermission() async {
    //FirebaseMessaging messaging = FirebaseMessaging.instance;

    // NotificationSettings settings = await messaging.requestPermission(
    //   alert: true,
    //   announcement: false,
    //   badge: true,
    //   carPlay: false,
    //   criticalAlert: false,
    //   provisional: false,
    //   sound: true,
    // );
    //
    // if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    //   print('User granted permission');
    // } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
    //   print('User granted provisional permission');
    // } else {
    //   print('User declined or has not accepted permission');
    // }
  }

  void listenFCM(BuildContext context) async {
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      ///When App is killed or terminated
      if (message != null) {
        if (context.mounted) context.go(message.data['routes'] ?? '');
        // final NavigationService navigationService = locator<NavigationService>();
        // navigationService.navigateTo(message.data['routes'] ?? '');
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      ///When App is active
      LocalNotificationService.display(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      ///When App is on the background
      LocalNotificationService.display(message);
      //if (context.mounted) context.go(message.data['routes'] ?? '');
      // final NavigationService navigationService = locator<NavigationService>();
      // navigationService.navigateTo(message.data['routes'] ?? '');
    });
  }

  void loadFCM() async {
    // if (!kIsWeb) {
    //   channel = const AndroidNotificationChannel(
    //     'high_importance_channel', // id
    //     'High Importance Notifications', // title
    //     importance: Importance.max,
    //     enableVibration: true,
    //   );
    //
    //   flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    //
    //   /// Create an Android Notification Channel.
    //   ///
    //   /// We use this channel in the `AndroidManifest.xml` file to override the
    //   /// default FCM channel to enable heads up notifications.
    //   await flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
    //
    //   /// Update the iOS foreground notification presentation options to allow
    //   /// heads up notifications.
    //   await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    //     alert: true,
    //     badge: true,
    //     sound: true,
    //   );
    // }
  }
}
