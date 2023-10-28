import 'package:flutter/material.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {

  void signOut() {
    // get auth service
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Betting 11/admin'),
        actions: [
          IconButton(onPressed: signOut, icon: const Icon(Icons.logout))
        ],
        backgroundColor: Colors.redAccent,
      )
    );
  }
}