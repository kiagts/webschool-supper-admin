import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

// @pragma('vm:entry-point')
// void notificationTapBackground(NotificationResponse notificationResponse) {
//   // ignore: avoid_print
//   print('notification(${notificationResponse.id}) action tapped: '
//       '${notificationResponse.actionId} with'
//       ' payload: ${notificationResponse.payload}');
//   if (notificationResponse.input?.isNotEmpty ?? false) {
//     // ignore: avoid_print
//     print('notification action tapped with input: ${notificationResponse.input}');
//   }
// }

class Note {
  final String route;
  final Map data;

  Note({required this.route, required this.data});

  //Add these methods below
  factory Note.fromJsonString(String str) => Note._fromJson(jsonDecode(str));
  String toJsonString() => jsonEncode(_toJson());

  factory Note._fromJson(Map<String, dynamic> json) => Note(route: json['route'], data: json['data']);

  Map<String, dynamic> _toJson() => {'route': route, 'data': data};
}

class ReceivedNotification {
  ReceivedNotification({required this.id, required this.title, required this.body, required this.payload});

  final int id;
  final String? title;
  final String? body;
  final String? payload;
}

final StreamController<ReceivedNotification> didReceiveLocalNotificationStream = StreamController<ReceivedNotification>.broadcast();
final StreamController<String?> selectNotificationStream = StreamController<String?>.broadcast();

/// A notification action which triggers a url launch event
const String urlLaunchActionId = 'id_1';

/// A notification action which triggers a App navigation event
const String navigationActionId = 'id_3';

class LocalNotificationService {
  //static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static void getBackgroundNotification(BuildContext context) async {
    // NotificationAppLaunchDetails? notificationAppLaunchDetails = await _notificationsPlugin.getNotificationAppLaunchDetails();
    // if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
    //   Note payloadMessage = Note.fromJsonString(notificationAppLaunchDetails!.notificationResponse?.payload ?? '');
    //   if (context.mounted) context.go(payloadMessage.route);
    //   // final NavigationService navigationService = locator<NavigationService>();
    //   // navigationService.navigateTo(payloadMessage.route);
    // }
  }

  static void initialize() async {
    // const InitializationSettings initializationSettings = InitializationSettings(android: AndroidInitializationSettings("@mipmap/ic_launcher"));
    //
    // await _notificationsPlugin.initialize(
    //   initializationSettings,
    //   onDidReceiveNotificationResponse: (NotificationResponse notificationResponse) {
    //     switch (notificationResponse.notificationResponseType) {
    //       case NotificationResponseType.selectedNotification:
    //         selectNotificationStream.add(notificationResponse.payload);
    //         break;
    //       case NotificationResponseType.selectedNotificationAction:
    //         if (notificationResponse.actionId == navigationActionId) {
    //           selectNotificationStream.add(notificationResponse.payload);
    //         }
    //         break;
    //     }
    //   },
    //   onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    // );
  }

  static Future<Uint8List> _getByteArrayFromUrl(String url) async {
    final http.Response response = await http.get(Uri.parse(url));
    return response.bodyBytes;
  }

  void _configureDidReceiveLocalNotificationSubject() {
    didReceiveLocalNotificationStream.stream.listen((ReceivedNotification receivedNotification) async {});
  }

  void configureSelectNotificationSubject(BuildContext context) {
    selectNotificationStream.stream.listen((String? payload) async {
      Note payloadMessage = Note.fromJsonString(payload!);
      // final NavigationService navigationService = locator<NavigationService>();
      // navigationService.navigateTo(payloadMessage.route);
      context.go(payloadMessage.route);
    });
  }

  static void display(RemoteMessage message) async {
    // const AndroidNotificationChannel channel = AndroidNotificationChannel(
    //   'high_importance_channel', // id
    //   'High Importance Notifications', // title
    //   importance: Importance.max,
    // );
    //
    // await _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(channel);
    //
    // try {
    //   final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    //
    //   Note payloadData = Note(route: message.data["routes"] ?? '/', data: message.data);
    //   //Convert to Json String
    //   String payloadDataJsonString = payloadData.toJsonString();
    //
    //   ByteArrayAndroidBitmap? largeIcon;
    //   ByteArrayAndroidBitmap? bigPicture;
    //   String title = message.data['title'] ?? (message.notification?.title ?? 'New Notification');
    //   String body = message.data['body'] ?? (message.notification?.body ?? 'Open App to show the notification');
    //   bool isChat = message.data['type'] == 'chat';
    //
    //   if ((message.data['bigPictureUrl'] ?? '') != '') {
    //     try {
    //       var getImage = await _getByteArrayFromUrl(message.data['bigPictureUrl'] ?? '');
    //       bigPicture = ByteArrayAndroidBitmap(getImage);
    //     } catch (_) {}
    //   }
    //
    //   if ((message.data['largeIconUrl'] ?? '') != '') {
    //     try {
    //       var getImage2 = await _getByteArrayFromUrl(message.data['largeIconUrl'] ?? '');
    //       largeIcon = ByteArrayAndroidBitmap(getImage2);
    //     } catch (_) {}
    //   }
    //
    //   NotificationDetails notificationDetails;
    //
    //   DefaultStyleInformation? style;
    //
    //   if (isChat) {
    //     final Person user = Person(
    //       name: title,
    //       key: 'user',
    //       bot: true,
    //       icon: ByteArrayAndroidIcon(await cropRounded(message.data['largeIconUrl'])),
    //     );
    //
    //     final List<Message> messages = <Message>[
    //       Message(body, DateTime.now(), null),
    //     ];
    //     style = MessagingStyleInformation(
    //       user,
    //       groupConversation: true,
    //       conversationTitle: "#chat",
    //       htmlFormatContent: true,
    //       htmlFormatTitle: true,
    //       messages: messages,
    //     );
    //   } else {
    //     style = bigPicture == null
    //         ? null
    //         : BigPictureStyleInformation(
    //             bigPicture,
    //             contentTitle: title,
    //             htmlFormatContentTitle: true,
    //             summaryText: body,
    //             htmlFormatSummaryText: true,
    //           );
    //   }
    //
    //   notificationDetails = NotificationDetails(
    //     android: AndroidNotificationDetails(
    //       channelShowBadge: true,
    //       playSound: true,
    //       channel.id,
    //       channel.name,
    //       importance: Importance.max,
    //       priority: Priority.high,
    //       styleInformation: style, // bigPicture == null ? null : style,
    //       largeIcon: largeIcon,
    //     ),
    //   );
    //
    //   await _notificationsPlugin.show(id, title, body, notificationDetails, payload: payloadDataJsonString);
    // } on Exception catch (e) {
    //   print(e);
    // }
  }

  static Future<Uint8List> cropRounded(String imageUrl) async {
    final http.Response response = await http.get(Uri.parse(imageUrl));

    ui.Image imageData = await bytesToImage(response.bodyBytes);

    var recorder = ui.PictureRecorder();
    var canvas = Canvas(recorder);
    var imageSize = Size(imageData.width.toDouble(), imageData.height.toDouble());
    var boundsToCrop = Rect.fromCenter(center: imageSize.center(Offset.zero), width: imageSize.shortestSide, height: imageSize.shortestSide);
    var matrix = Matrix4.translationValues(-boundsToCrop.topLeft.dx, -boundsToCrop.topLeft.dy, 0).storage;
    var paint = Paint()..shader = ImageShader(imageData, TileMode.clamp, TileMode.clamp, matrix);
    var radius = imageSize.shortestSide / 2;
    canvas.drawCircle(Offset(radius, radius), radius, paint);

    ui.Image cropped = await recorder.endRecording().toImage(imageSize.shortestSide.toInt(), imageSize.shortestSide.toInt());
    var byteData = await cropped.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static Future<ui.Image> bytesToImage(Uint8List imgBytes) async {
    ui.Codec codec = await ui.instantiateImageCodec(imgBytes);
    ui.FrameInfo frame;
    try {
      frame = await codec.getNextFrame();
    } finally {
      codec.dispose();
    }
    return frame.image;
  }
}
