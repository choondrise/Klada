import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:klada/database_manager.dart';
import 'package:klada/services/auth/auth_service.dart';

class NotificationManager {

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  final firebaseMessaging = FirebaseMessaging.instance;
  final DatabaseManager databaseManager = DatabaseManager();

  Future<void> initialize(AuthService authService) async {
    await firebaseMessaging.requestPermission();
    await firebaseMessaging.getInitialMessage();

    var androidInitialize = const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iOSInitialize = const DarwinInitializationSettings(
      requestAlertPermission: true, 
      requestBadgePermission: true, 
      requestCriticalPermission: true
    );
    var initializationSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings, 
      onDidReceiveBackgroundNotificationResponse: backgroundNotificationHandler,
      onDidReceiveNotificationResponse: notificationHandler,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
        message.notification!.body.toString(), htmlFormatBigText: true,
        contentTitle: message.notification!.title.toString(), htmlFormatContentTitle: true
      );
      AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        'notifications', 'notifications', importance: Importance.high,
        styleInformation: bigTextStyleInformation, priority: Priority.high, playSound: true
      );
      NotificationDetails notificationDetails = NotificationDetails(android: androidNotificationDetails, iOS: const DarwinNotificationDetails());
      await flutterLocalNotificationsPlugin.show(
        0, 
        message.notification?.title, 
        message.notification?.body, 
        notificationDetails, 
        payload: message.data['title']
      );
    });

    User? user = authService.currentUser;

    firebaseMessaging.getToken().then((token) {
      databaseManager.setFieldForUsername(user!.email.toString(), 'token', token.toString());
    });

    firebaseMessaging.onTokenRefresh.listen((newToken) {
      databaseManager.setFieldForUsername(user!.email.toString(), 'token', newToken.toString());
    });
  }

  Future<String> retrieveFCMToken() async {
    return (await FirebaseMessaging.instance.getToken())!;
  }

  void backgroundNotificationHandler(NotificationResponse notificationResponse) async {
    try {
      if (notificationResponse.payload != null && notificationResponse.payload!.isNotEmpty) {

      } else {}
    } catch (e) {}
  
    return;
  }

  void notificationHandler(details) {
    try {
      if (details.payload != null && details.payload!.isNotEmpty) {

      } else {}
    } catch (e) {}
  
    return;
  }

}
