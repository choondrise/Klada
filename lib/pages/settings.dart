import 'package:flutter/material.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  final SharedPreferences prefs;

  const SettingsPage({
    super.key,
    required this.prefs
  });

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

  void initPrefs() {
    if (widget.prefs.getBool('notifications') == null) {
      widget.prefs.setBool('notifications', receiveNotifications);
    } else {
      receiveNotifications = widget.prefs.getBool('notifications')!;
    }
  }

  @override
  Widget build(BuildContext context) {
    initPrefs();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.black,
        // titleTextStyle: Theme.of(context).appBarTheme.titleTextStyle,
        title: const Text('Postavke', style: TextStyle(color: Colors.black),),
        centerTitle: true,
        actions: [
          IconButton(onPressed: signOut, icon: const Icon(Icons.logout))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            ListTile(
              title: const Text('Obavijesti'),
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