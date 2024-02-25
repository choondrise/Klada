import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String username;
  final Timestamp expiryDate;
  final String deviceId;
  String token;

  User({
    required this.username,
    required this.expiryDate,
    required this.deviceId,
    required this.token
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'expiryDate': expiryDate,
      'devideId': deviceId,
      'token': token
    };
  }
}