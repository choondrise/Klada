import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/firebase_options.dart';
import 'package:klada/pages/admin/admin_chat.dart';
import 'package:klada/pages/admin/admin_home.dart';
import 'package:klada/pages/admin/admin_stats.dart';
import 'package:klada/pages/admin/users.dart';
import 'package:klada/pages/user/chat.dart';
import 'package:klada/pages/user/home.dart';
import 'package:klada/pages/rules.dart';
import 'package:klada/pages/user/stats.dart';
import 'package:klada/services/auth/auth_gate.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/services/shared_preferences_helper.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter_windowmanager/flutter_windowmanager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate();
  // await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);

  SharedPreferences prefs = await SharedPreferences.getInstance();
  await SharedPreferencesHelper().init(prefs);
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

class MyApp extends StatefulWidget {
  final SharedPreferences prefs;

  const MyApp({
    Key? key,
    required this.prefs,
  }) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();

  static State<MyApp>? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  final NotificationManager notificationManager = NotificationManager();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        theme: ThemeData(
          primaryColor: CustomColors.primaryColorDark,
          colorScheme: ColorScheme.fromSwatch().copyWith(
            background: CustomColors.secondaryColor,
          ),
        ),
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: SnackbarService.scaffoldMessengerKey,
        home: AuthGate(prefs: widget.prefs),
        routes: {
          '/home': (context) => const HomePage(),
          '/room_1': (context) => const ChatPage(
                pageName: 'room_1',
                isRoom: true,
              ),
          '/room_2': (context) =>
              const ChatPage(pageName: 'room_2', isRoom: true),
          '/room_3': (context) => const ChatPage(
                pageName: 'room_3',
                isRoom: true,
              ),
          '/room_premium': (context) => const ChatPage(
            pageName: 'room_premium',
            isRoom: true,
          ),
          '/room_locked': (context) => const ChatPage(
            pageName: 'room_locked',
            isRoom: true,
          ),
          '/admin_room_1': (context) => const AdminChatPage(
                pageName: 'room_1',
                isRoom: true,
              ),
          '/admin_room_2': (context) => const AdminChatPage(
                pageName: 'room_2',
                isRoom: true,
              ),
          '/admin_room_3': (context) => const AdminChatPage(
                pageName: 'room_3',
                isRoom: true,
              ),
          '/admin_room_premium': (context) => const AdminChatPage(
                pageName: 'room_premium',
                isRoom: true,
          ),
          '/admin_room_locked': (context) => const AdminChatPage(
                pageName: 'room_locked',
                isRoom: true,
          ),
          '/news': (context) => const ChatPage(
                pageName: 'news',
                isRoom: false,
              ),
          '/stats': (context) => const StatsPage(),
          '/rules': (context) =>
              const RulesPage(),
          '/users': (context) => const UsersPage(),
          '/admin_home': (context) => const AdminHomePage(),
          '/admin_stats': (context) => const AdminStatsPage(),
          '/admin_news': (context) => const AdminChatPage(
                pageName: 'news',
                isRoom: false,
              ),
          '/admin_rules': (context) => const RulesPage(),
        });
  }
}
