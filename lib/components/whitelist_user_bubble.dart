import 'package:flutter/material.dart';

class WhitelistUserBubble extends StatelessWidget {
  final String username;

  const WhitelistUserBubble({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.transparent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(username, style: const TextStyle(fontSize: 18, color: Colors.black))
        ],
      ),
    );
  }
}