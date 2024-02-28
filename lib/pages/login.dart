import 'package:flutter/material.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/components/snackbar_service.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {

  final void Function()? onTap;

  const LoginPage({
    super.key,
    required this.onTap
  });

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
      await authService.signInWithEmailAndPassword(emailController.text, passwordController.text);
    } catch (e) {
      SnackbarService.showSnackbar("Can't log in from multiple devices.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade300,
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
                    const Icon(
                      Icons.analytics,
                      size: 120,
                      color: Colors.deepOrange,
                    ),
                      
                    // application name
                    const Text(
                      "Betting 11",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                      ),
                    ),
              
                    const SizedBox(height: 50),
                        
                    // email input field
                    CustomTextField(
                      controller: emailController, 
                      hintText: 'Email', 
                      obscureText: false
                    ),
                        
                    const SizedBox(height: 25),
              
                    // password input field
                    CustomTextField(
                      controller: passwordController, 
                      hintText: 'Password', 
                      obscureText: true
                    ),
              
                    const SizedBox(height: 25),
              
                    // login button
                    CustomButton(onTap: signIn, text: 'Sign in'),
              
                    const SizedBox(height: 25,),
              
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Not a member?"),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: const Text(
                            "Register now",
                            style: TextStyle(
                              fontWeight: FontWeight.bold
                            ),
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