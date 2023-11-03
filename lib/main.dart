import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:klada/firebase_options.dart';
import 'package:klada/pages/admin/admin_forum.dart';
import 'package:klada/pages/admin/admin_home.dart';
import 'package:klada/pages/admin/admin_stats.dart';
import 'package:klada/pages/admin/users.dart';
import 'package:klada/pages/user/forum.dart';
import 'package:klada/pages/user/home.dart';
import 'package:klada/pages/user/news.dart';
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
  SharedPreferences prefs = await SharedPreferences.getInstance();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // systemStatusBarContrastEnforced: true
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

class MyApp extends StatelessWidget {

  final SharedPreferences prefs;

  const MyApp({
    Key? key,
    required this.prefs,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(prefs: prefs),
      routes: {
        '/home': (context) => const HomePage(),
        '/forum': (context) => const ForumPage(),
        '/news': (context) => const NewsPage(),
        '/stats': (context) => const StatsPage(),
        '/rules': (context) => const RulesPage(),
        '/users': (context) => const UsersPage(),
        '/settings': (context) => const SettingsPage(),
        '/admin_forum': (context) => const AdminForumPage(),
        '/admin_home': (context) => const AdminHomePage(),
        '/admin_stats': (context) => const AdminStatsPage()
      }
    );
  }
}