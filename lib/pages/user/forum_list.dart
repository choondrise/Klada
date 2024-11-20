import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/background.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_card.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/services/shared_preferences_helper.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:provider/provider.dart';

class ForumListPage extends StatefulWidget {
  const ForumListPage({super.key});

  @override
  State<ForumListPage> createState() => _ForumListPageState();
}

class _ForumListPageState extends State<ForumListPage> {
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
    SharedPreferencesHelper sharedPreferencesHelper = SharedPreferencesHelper();
    String subscription = sharedPreferencesHelper.getString('subscription');

    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      body: Stack(
        children: [
          const BackgroundImage(), 
          Center(
            child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomCard(
                      onTap: () {
                        Navigator.pushNamed(context, '/room_1');
                      },
                      text: "Gold 1 🏆💰",
                      icon: Icons.star_purple500),
                  const SizedBox(height: 5),
                  CustomCard(
                      onTap: () {
                        Navigator.pushNamed(context, '/room_2');
                      },
                      text: "Gold 2 🏆💰",
                      icon: Icons.star_purple500),
                  const SizedBox(height: 5),
                  CustomCard(
                      onTap: () {
                        Navigator.pushNamed(context, '/room_3');
                      },
                      text: "Gold 3 🏆💰",
                      icon: Icons.star_purple500),
                  const SizedBox(height: 5),
                  CustomCard(
                      onTap: () {
                        Navigator.pushNamed(context, '/room_premium');
                      },
                      text: "Premium 💎💰",
                      icon: Icons.workspace_premium_sharp),
                  const SizedBox(height: 5),
                  subscription == 'premium'
                      ? CustomCard(
                          onTap: () {
                            Navigator.pushNamed(context, '/room_locked');
                          },
                          text: "Diamond",
                          icon: Icons.diamond,
                        )
                      : CustomCard(
                          onTap: () {
                            SnackbarService.showSnackbar(
                                "Niste pretplaćeni na Premium paket.");
                          },
                          text: "Locked",
                          icon: Icons.diamond,
                          isActive: false,
                        ),
                ],
              ),
            ),
        )),
      ]),
    );
  }
}
