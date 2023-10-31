import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/pages/admin/admin_home.dart';
import 'package:klada/pages/user/home.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/auth/login_or_register.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {

  const AuthGate({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final AuthService authService = context.read<AuthService>();

    return Scaffold(
      body: StreamBuilder(
        stream:  FirebaseAuth.instance.authStateChanges(),
        builder:(context, snapshot) {
          // logged in
          if (snapshot.hasData) {
            // authService.checkIfAdmin(snapshot.data!.email.toString());
            if (authService.isAdmin) {
              return const AdminHomePage();
            } else {
              return const HomePage();
            }
          }
          // not logged in
          else {
            return const LoginOrRegister();
          }
        },
      ),
    );
  }
}