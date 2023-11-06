import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  void signOut() {
    // get auth service
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("Betting 11", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),),
          actions: [
            IconButton(onPressed: signOut, icon: const Icon(Icons.logout, color: Colors.black,))
          ],
          backgroundColor: Colors.white
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 100.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/admin_forum');
              }, text: "Forum"),
              const SizedBox(height: 25),

              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/admin_news');
              }, text: "Vijesti"),
              const SizedBox(height: 25),

              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/admin_stats');
              }, text: "Statistika"),
              const SizedBox(height: 25),

              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/rules');
              }, text: "Pravila"),
              const SizedBox(height: 25),

              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/users');
              }, text: "Korisnici"),
              const SizedBox(height: 25),

              CustomButton(onTap: () {
                Navigator.pushNamed(context, '/settings');
              }, text: "Postavke"),
            ],
          ),
        )
      ),
    );
  }
}