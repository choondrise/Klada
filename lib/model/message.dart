import 'package:cloud_firestore/cloud_firestore.dart';

class Message {
  final String senderId;
  final String senderEmail;
  final String message;
  final bool isPicture;
  final Timestamp timestamp;

  Message({
    required this.senderId,
    required this.senderEmail,
    required this.message,
    required this.isPicture,
    required this.timestamp
  });

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderEmail': senderEmail,
      'message': message,
      'isPicture': isPicture,
      'timestamp': timestamp
    };
  }
}