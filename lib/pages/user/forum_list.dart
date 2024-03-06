import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_card.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/shared_preferences_helper.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:provider/provider.dart';

class ForumListPage extends StatefulWidget {

  const ForumListPage({
    super.key
  });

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
      backgroundColor: CustomColors.backgroundColor,
      body: Center(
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
                  text: "Soba - 1",
                  icon: Icons.article
                ),
                const SizedBox(height: 5),
                
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/room_2');
                  }, 
                  text: "Soba - 2",
                  icon: Icons.article
                ),
                const SizedBox(height: 5),

                subscription == 'premium' ? 
                  CustomCard(
                    onTap: () {
                      Navigator.pushNamed(context, '/room_3');
                    }, 
                    text: "Soba - 3",
                    icon: Icons.article,
                  ) :
                  CustomCard(
                    onTap: () {
                      SnackbarService.showSnackbar("Niste pretplaćeni na Premium paket.");
                    }, 
                    text: "Soba - 3",
                    icon: Icons.article,
                    isActive: false,
                  ),
              ],
            ),
          ),
        )
      ),
    );
  }
}