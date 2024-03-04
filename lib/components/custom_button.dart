import 'package:flutter/material.dart';
import 'package:flutter_animated_button/flutter_animated_button.dart';
import 'package:klada/components/colors.dart';


class CustomButton extends StatelessWidget {
 
  final void Function()? onTap;
  final String text;

  const CustomButton({
    super.key,
    required this.onTap,
    required this.text
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CustomColors.primaryColor,
        borderRadius: BorderRadius.all(Radius.circular(5))),
        child: Center(child: AnimatedButton(
          borderRadius: 5.0,
          backgroundColor: CustomColors.primaryColor,
          onPress: onTap,
          text: text,
          textStyle: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16
            ),
          transitionType: TransitionType.LEFT_TO_RIGHT,
          animationDuration: const Duration(milliseconds: 200),
          selectedTextColor: Colors.black,
        )
      ),
    );
  }

}