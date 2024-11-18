import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/pages/admin/admin_chat.dart';
import 'package:klada/pages/admin/admin_forum_list.dart';
import 'package:klada/pages/admin/admin_stats.dart';
import 'package:klada/pages/admin/users.dart';
import 'package:klada/pages/rules.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _selectedIndex = 2;

  final List<Widget> _pages = [
    const AdminChatPage(
      pageName: "news",
      isRoom: false,
    ),
    const AdminStatsPage(),
    const AdminForumListPage(),
    const RulesPage(),
    const UsersPage(),
  ];

  void signOut() {
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      appBar: AppBar(
        title: const Text(
          'Kladalytics / Admin',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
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
      bottomNavigationBar: BottomNavigationBar(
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
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Korisnici',
          ),
        ],
      ),
    );
  }
}
