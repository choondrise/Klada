import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:klada/components/custom_text_field.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:klada/services/auth/auth_service.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {

  final Function()? onTap;

  const RegisterPage({
    super.key,
    required this.onTap
  });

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
      SnackbarService.showSnackbar("Passwords do not match. Please try again.");
      return;
    }
      
    final authService = Provider.of<AuthService>(context, listen: false);

    try {
      await authService.signUpWithEmailAndPassword(
        emailController.text,
        passwordController.text,
      );
    } catch (e) {
      SnackbarService.showSnackbar("Error while trying to sign up. Please try again.");      
    } 
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.backgroundColor,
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
                      color: Colors.white,
                    ),
                      
                    // application name
                    const Text(
                      "Betting 11",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white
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
              
                    // confirm password input field
                    CustomTextField(
                      controller: confirmPasswordController, 
                      hintText: 'Confirm password', 
                      obscureText: true
                    ),
              
                    const SizedBox(height: 25),
              
                    // login button
                    CustomButton(onTap: signUp, text: 'Sign Up'),
              
                    const SizedBox(height: 25,),
              
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already a member?", style: TextStyle(color: Colors.white),),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: widget.onTap,
                          child: const Text(
                            "Sign In now",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white
                            ),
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