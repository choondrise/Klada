import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/custom_card.dart';
import 'package:klada/notification/notification_manager.dart';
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
      appBar: AppBar(
        title: Text('Betting 11 / $username', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),), 
        actions: [
          IconButton(onPressed: signOut, icon: const Icon(Icons.logout, color: Colors.black,))
        ], 
        backgroundColor: Colors.red,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/forum');
                  }, 
                  text: "Forum",
                  icon: Icons.forum),
                const SizedBox(height: 5),
                
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/news');
                  }, 
                  text: "Vijesti",
                  icon: Icons.article),
                const SizedBox(height: 5),
                
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/stats');
                  }, 
                  text: "Statistika",
                  icon: Icons.bar_chart),
                const SizedBox(height: 5),
                
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/rules');
                  }, 
                  text: "Pravila",
                  icon: Icons.rule),
                const SizedBox(height: 5),
                
                CustomCard(
                  onTap: () {
                    Navigator.pushNamed(context, '/settings');
                  }, 
                  text: "Postavke",
                  icon: Icons.settings),
              ],
            ),
          ),
        )
      ),
    );
  }
}