import 'package:flutter/material.dart';
import 'package:klada/components/colors.dart';

class CustomCard extends StatelessWidget {
  final void Function()? onTap;
  final IconData icon;
  final String text;
  final bool isActive;

  const CustomCard({
    Key? key,
    required this.onTap,
    required this.text,
    required this.icon,
    this.isActive = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color color = isActive ? Colors.white : Colors.white54;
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
                borderRadius:
                    BorderRadius.circular(10), // Set BorderRadius for InkWell
                color: CustomColors.primaryColorDark),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: isActive
                      ? Icon(icon, size: 40, color: Colors.white)
                      : const Icon(Icons.lock_rounded,
                          size: 40, color: Colors.white54),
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
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: color,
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
