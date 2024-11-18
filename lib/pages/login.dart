import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  final void Function()? onTap;

  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // text controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // sign in user
  void signIn() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.signInWithEmailAndPassword(
          emailController.text, passwordController.text);
    } catch (e) {
      if (e is FirebaseAuthException) {
        SnackbarService.showSnackbar(e.code);
      } else {
        SnackbarService.showSnackbar(e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // image logo
                    Image.asset('assets/ic_launcher.png', height: 120),
                    const SizedBox(height: 10),
                    // application name
                    const Text(
                      "Kladalytics",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),

                    const SizedBox(height: 50),

                    // email input field
                    CustomTextField(
                        controller: emailController,
                        hintText: 'E-mail',
                        obscureText: false),

                    const SizedBox(height: 25),

                    // password input field
                    CustomTextField(
                        controller: passwordController,
                        hintText: 'Lozinka',
                        obscureText: true),

                    const SizedBox(height: 25),

                    // login button
                    CustomButton(onTap: signIn, text: 'Prijavi se'),

                    const SizedBox(
                      height: 25,
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Nisi član?",
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: const Text(
                            "Registriraj se",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ],
                    ),

                    // remember me checkbutton
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
