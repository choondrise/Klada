import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String username;
  final Timestamp expiryDate;

  User({
    required this.username,
    required this.expiryDate
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'expiryDate': expiryDate
    };
  }
}