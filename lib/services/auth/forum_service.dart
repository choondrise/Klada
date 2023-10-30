import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:klada/model/message.dart';

class ChatService extends ChangeNotifier {

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendMessage(String message, String page) async {
    // get current admin
    final String currentUserId = _firebaseAuth.currentUser!.uid;
    final String currentUserEmail = _firebaseAuth.currentUser!.email.toString();
    final Timestamp timestamp = Timestamp.now();

    // create a new message
    Message newMessage = Message(senderId: currentUserId, senderEmail: currentUserEmail, message: message, timestamp: timestamp);

    // add new message to the database
    await _firestore
      .collection('messages')
      .doc(page)
      .collection('messages')
      .add(newMessage.toMap());
  }

  Stream<QuerySnapshot> getMessages(String page) {
    return _firestore
      .collection('messages')
      .doc(page)
      .collection('messages')
      .orderBy('timestamp', descending: false)
      .snapshots();
  }

}