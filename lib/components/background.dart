import 'package:flutter/material.dart';

class BackgroundImage extends StatelessWidget {

  const BackgroundImage({super.key});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.25,
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background.png"),
            fit: BoxFit.none, // Adjust as needed (cover, contain, etc.)
          ),
        ),
      ),
    );
  }
}