import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:klada/firebase_options.dart';
import 'package:klada/pages/admin/admin_chat.dart';
import 'package:klada/pages/admin/admin_home.dart';
import 'package:klada/pages/admin/admin_stats.dart';
import 'package:klada/pages/admin/users.dart';
import 'package:klada/pages/user/chat.dart';
import 'package:klada/pages/user/home.dart';
import 'package:klada/pages/rules.dart';
import 'package:klada/pages/settings.dart';
import 'package:klada/pages/user/stats.dart';
import 'package:klada/services/auth/auth_gate.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
 
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseMessaging.instance.getInitialMessage();

  SharedPreferences prefs = await SharedPreferences.getInstance();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthService(prefs: prefs)),
      ],
      child: MyApp(prefs: prefs),
    ),
  );
}

void backgroundNotificationHandler(NotificationResponse notificationResponse) async {
  try {
    if (notificationResponse.payload != null && notificationResponse.payload!.isNotEmpty) {

    } else {

    }
  } catch (e) {

  }
  return;
}

class MyApp extends StatefulWidget {

  final SharedPreferences prefs;

  const MyApp({
    Key? key,
    required this.prefs,
  }) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState? of(BuildContext context) => context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<String> _retrieveFCMToken() async {
    String fcmToken = (await FirebaseMessaging.instance.getToken())!;
    return fcmToken;
  }

  @override
  void initState() {
    super.initState();
    initInfo();
  }

  void initInfo() {
    var androidInitialize = const AndroidInitializationSettings('@mipmap/ic_launcher');
    var iOSInitialize = const DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    flutterLocalNotificationsPlugin.initialize(initializationSettings, onDidReceiveBackgroundNotificationResponse: backgroundNotificationHandler);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      print(".....................onMessage.....................");
      print("onMessage: ${message.notification?.title}/${message.notification?.body}}");
      BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
        message.notification!.body.toString(), htmlFormatBigText: true,
        contentTitle: message.notification!.title.toString(), htmlFormatContentTitle: true
      );
      AndroidNotificationDetails androidNotificationDetails = AndroidNotificationDetails(
        'notifications', 'notifications', importance: Importance.high,
        styleInformation: bigTextStyleInformation, priority: Priority.high, playSound: true
      );
      NotificationDetails notificationDetails = NotificationDetails(android: androidNotificationDetails, iOS: const DarwinNotificationDetails());
      await flutterLocalNotificationsPlugin.show(0, message.notification?.title, message.notification?.body, notificationDetails, payload: message.data['title']);
    });
  }

  @override
  Widget build(BuildContext context) {
    Future<String> fcmToken = _retrieveFCMToken();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(prefs: widget.prefs, fcmToken: fcmToken),
      routes: {
        '/home': (context) => const HomePage(),
        '/forum': (context) => const ChatPage(pageName: 'forum'),
        '/news': (context) => const ChatPage(pageName: 'news'),
        '/stats': (context) => const StatsPage(),
        '/rules': (context) => const RulesPage(),
        '/users': (context) => const UsersPage(),
        '/settings': (context) => SettingsPage(prefs: widget.prefs),
        '/admin_forum': (context) => const AdminChatPage(pageName: 'forum'),
        '/admin_home': (context) => const AdminHomePage(),
        '/admin_stats': (context) => const AdminStatsPage(),
        '/admin_news': (context) => const AdminChatPage(pageName: 'news')
      }
    );
  }
}