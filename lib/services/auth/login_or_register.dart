import 'package:flutter/material.dart';
import 'package:klada/pages/login.dart';
import 'package:klada/pages/register.dart';

class LoginOrRegister extends StatefulWidget {
  final Future<String> fcmToken;

  const LoginOrRegister({
    super.key,
    required this.fcmToken
  });

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  // show login initially
  bool showLoginPage = true;

  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return LoginPage(onTap: togglePages);
    } else {
      return RegisterPage(onTap: togglePages, fcmToken: widget.fcmToken);
    }
  }
}