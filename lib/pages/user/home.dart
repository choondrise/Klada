import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/pages/rules.dart';
import 'package:klada/pages/user/chat.dart';
import 'package:klada/pages/user/forum_list.dart';
import 'package:klada/pages/user/stats.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/database_manager.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/services/shared_preferences_helper.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 2;

  final List<Widget> _pages = [
    const ChatPage(
      pageName: "news",
      isRoom: false,
    ),
    const StatsPage(),
    const ForumListPage(),
    const RulesPage()
  
  ];

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final NotificationManager notificationManager = NotificationManager();
  final DatabaseManager databaseManager = DatabaseManager();
  String? userId;
  SharedPreferencesHelper sharedPreferencesHelper = SharedPreferencesHelper();

  @override
  void initState() {
    super.initState();
    AuthService authService = Provider.of<AuthService>(context, listen: false);
    notificationManager.initialize(authService);
    initNotificationSettings();
  }

  void signOut() {
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  bool notificationSettings = true;
  bool _isLoading = true;

  Future<void> initNotificationSettings() async {
    userId = SharedPreferencesHelper().getString('userId');
    notificationSettings = await databaseManager.getNotificationSettings(userId!);
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> switchNotifications() async {
    setState(() {
      notificationSettings = !notificationSettings;
    });
    await databaseManager.setNotificationSettings(userId!, notificationSettings);
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    String username = authService.currentUser!.email.toString();
    username = username.split('@')[0];

    if (_isLoading) {
      return Center(
        child: LoadingAnimationWidget.waveDots(
        color: CustomColors.primaryColorDark,
        size: 40,
      ));
    }

    return Scaffold(
      backgroundColor: CustomColors.primaryColorDark,
      appBar: AppBar(
        title: Text(
          'Kladalytics / $username',
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
        ),
        actions: [
          IconButton(
              onPressed: switchNotifications,
              icon: Icon(
                notificationSettings
                ? Icons.notifications_active // Active icon
                : Icons.notifications_outlined,  // Inactive icon
                color: Colors.white,
              )),
          IconButton(
              onPressed: signOut,
              icon: const Icon(
                Icons.logout,
                color: Colors.white,
              ))
        ],
        backgroundColor: CustomColors.primaryColorDark,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10.0),
          topRight: Radius.circular(10.0),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: CustomColors.primaryColorDark,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white.withOpacity(0.5),
          showUnselectedLabels: true,
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(
                Icons.article,
              ),
              label: 'Vijesti',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Statistika',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.forum),
              label: 'Forumi',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.rule),
              label: 'Pravila',
            ),
          ],
        ),
      ),
    );
  }
}
