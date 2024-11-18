import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/database_manager.dart';
import 'package:klada/services/shared_preferences_helper.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final DatabaseManager databaseManager = DatabaseManager();
  String? userId;
  late AuthService authService;
  SharedPreferencesHelper sharedPreferencesHelper = SharedPreferencesHelper();

  // Define a list to hold the chat room names
  final List<String> chatRooms = [
    'room_1',
    'room_2',
    'room_3',
    'news',
    'rules'
  ];
  final List<String> chatNames = [
    'Soba 1',
    'Soba 2',
    'Soba 3',
    'Vijesti',
    'Pravila'
  ];
  final List<String> premiumChatRooms = ['room_3'];

  // Define a map to store the notification settings for each chat room
  Map<String, bool> notificationSettings = {};

  Future<void> initNotificationSettings() async {
    authService = Provider.of<AuthService>(context, listen: false);
    // userId = await databaseManager.getUserIdByUsername(authService.currentUser!.email!);
    userId = SharedPreferencesHelper().getString('userId');
    // notificationSettings = await databaseManager.getNotificationSettings(userId!);
  }

  Future<Widget> _buildListView() async {
    await initNotificationSettings();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Obavijesti',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: ListView.builder(
              itemCount: chatRooms.length,
              itemBuilder: (context, index) {
                final room = chatRooms[index];
                final roomName = chatNames[index];
                if (premiumChatRooms.contains(room) &&
                    sharedPreferencesHelper.getString('subscription') ==
                        'basic') {
                  return Container();
                }
                return ListTile(
                  title: Text(roomName,
                      style: const TextStyle(color: Colors.white)),
                  trailing: Switch(
                    activeColor: CustomColors.primaryColor,
                    inactiveThumbColor: Colors.grey.shade600,
                    value: notificationSettings[room] ?? false,
                    onChanged: (value) async {
                      setState(() {
                        notificationSettings[room] = value;
                      });
                      await databaseManager.setNotificationSettings(
                          userId!, value);
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _buildListView(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // Show an error message if the future throws an error
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          // Return the widget built from the future result
          return Scaffold(
            backgroundColor: CustomColors.secondaryColor,
            body: snapshot.data,
          );
        }
      },
    );
  }
}
