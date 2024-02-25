import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/pages/admin/admin_home.dart';
import 'package:klada/pages/user/home.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/auth/login_or_register.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthGate extends StatefulWidget {
  final SharedPreferences prefs;
  final Future<String> fcmToken;

  const AuthGate({
    super.key,
    required this.prefs,
    required this.fcmToken
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {

  Future<void> checkUserStatus() async {
    final AuthService authService = context.read<AuthService>();
    final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

    final user = firebaseAuth.currentUser;
    if (user == null) {
      return;
    }
    final String username = user.email.toString();
    await authService.checkIfAdmin(username);
    await authService.checkIfExists(username);
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    
    return FutureBuilder<void>(
      future: checkUserStatus(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: LoadingAnimationWidget.waveDots(
                color: Colors.deepOrange,
                size: 40,
              )
            )
          );
        } else if (snapshot.hasError) {
          return Text("Error: ${snapshot.error}");
        } else {
          return Scaffold(
            body: StreamBuilder(
              stream: firebaseAuth.authStateChanges(),
              builder:(context, snapshot) {
                // logged in
                if (snapshot.hasData) {
                  final bool isAdmin = widget.prefs.getBool('isAdmin') ?? false;
                  final bool userExists = widget.prefs.getBool('userExists') ?? false;
                  
                  if (isAdmin) {
                    return const AdminHomePage();
                  } else if (userExists) {
                    return const HomePage();
                  } else {
                    return LoginOrRegister(fcmToken: widget.fcmToken);
                  }
                } else {
                  return LoginOrRegister(fcmToken: widget.fcmToken);
                }
              },
            ),
          );
        }
      },
    );
  }
}