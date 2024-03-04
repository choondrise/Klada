import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';

class CustomCard extends StatelessWidget {
  final void Function()? onTap;
  final IconData icon;
  final String text;

  const CustomCard({
    Key? key,
    required this.onTap,
    required this.text,
    required this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 5,
      child: InkWell(
        borderRadius: BorderRadius.circular(10), // Set BorderRadius for InkWell
        onTap: onTap,
        child: SizedBox(
          height: 70,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10), // Set BorderRadius for InkWell
              color: CustomColors.primaryColor
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(icon, size: 40, color: Colors.white,),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Colors.white
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}