import 'package:flutter/material.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isDarkMode = false;
  bool followSystem = false;
  bool receiveNotifications = true;

  void signOut() {
    // get auth service
    Navigator.pop(context, '/settings');
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Postavke', style: TextStyle(color: Colors.black),),
        actions: [
          IconButton(
            onPressed: () {
              signOut();
            }, 
            icon: const Icon(Icons.logout, color: Colors.black,))
        ],
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            ListTile(
              title: const Text('Dark Mode'),
              trailing: Switch(
                activeColor: Colors.amberAccent,
                value: isDarkMode,
                onChanged: (value) {
                  setState(() {
                    isDarkMode = value;
                  });
                },
              ),
            ),
            ListTile(
              title: const Text('Follow System Settings'),
              trailing: Switch(
                activeColor: Colors.amberAccent,
                value: followSystem,
                onChanged: (value) {
                  setState(() {
                    followSystem = value;
                  });
                },
              ),
            ),
            ListTile(
              title: const Text('Notifications'),
              trailing: Switch(
                activeColor: Colors.amberAccent,
                value: receiveNotifications,
                onChanged: (value) {
                  setState(() {
                    receiveNotifications = value;
                  });
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}