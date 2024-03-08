import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/pages/user/forum_list.dart';
import 'package:klada/pages/settings.dart';
import 'package:klada/pages/user/chat.dart';
import 'package:klada/pages/user/stats.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  int _selectedIndex = 2;

  final List<Widget> _pages = [
    const ChatPage(pageName: "news", isRoom: false,),
    const StatsPage(),
    const ForumListPage(),
    const ChatPage(pageName: "rules", isRoom: false,),
    const SettingsPage(),
  ];

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final NotificationManager notificationManager = NotificationManager();

  @override
  void initState() {
    super.initState();
    AuthService authService = Provider.of<AuthService>(context, listen: false);
    notificationManager.initialize(authService);
  }

  void signOut() {
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    String username = authService.currentUser!.email.toString();
    return Scaffold(
      backgroundColor: CustomColors.backgroundColor,
      appBar: AppBar(
        title: Text('Betting 11 / $username', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),), 
        actions: [
          IconButton(onPressed: signOut, icon: const Icon(Icons.logout, color: Colors.white,))
        ], 
        backgroundColor: CustomColors.primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10.0),
            topRight: Radius.circular(10.0),
          ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: CustomColors.primaryColor,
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
              icon: Icon(Icons.article,),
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
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Postavke',
            ),
          ],
        ),
      ),
    );
  }
}