import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;

  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // text controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // sign up user
  void signUp() async {
    if (passwordController.text != confirmPasswordController.text) {
      SnackbarService.showSnackbar("Lozinke se ne podudaraju. Pokušajte ponovo.");
      return;
    }

    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.signUpWithEmailAndPassword(
        emailController.text,
        passwordController.text,
      );
    } catch (e) {
      SnackbarService.showSnackbar(
          "Greška prilikom prijave. Pokušajte ponovo.");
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
                    // logo
                    Image.asset('assets/ic_launcher.png', height: 120),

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

                    // confirm password input field
                    CustomTextField(
                        controller: confirmPasswordController,
                        hintText: 'Potvrdi lozinku',
                        obscureText: true),

                    const SizedBox(height: 25),

                    // login button
                    CustomButton(onTap: signUp, text: 'Registriraj se'),

                    const SizedBox(
                      height: 25,
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Već si član?",
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: const Text(
                            "Prijavi se",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        )
                      ],
                    ),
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
