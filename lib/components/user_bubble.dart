import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserBubble extends StatelessWidget {
  final String username;
  final Timestamp expiryDate;

  const UserBubble({
    super.key,
    required this.username,
    required this.expiryDate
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
          Text(username, style: const TextStyle(fontSize: 18, color: Colors.black)),
          const SizedBox(width: 10),
          Text(DateFormat('dd/MM/yyyy').format(expiryDate.toDate()), style: const TextStyle(fontSize: 14, color: Colors.black))
        ],
      ),
    );
  }
}