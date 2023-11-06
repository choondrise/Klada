import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:klada/model/message.dart';
import 'package:uuid/uuid.dart';

class ChatService extends ChangeNotifier {

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> sendMessage(String message, String page, bool isPicture) async {
    final String currentUserId = _firebaseAuth.currentUser!.uid;
    final String currentUserEmail = _firebaseAuth.currentUser!.email.toString();
    final Timestamp timestamp = Timestamp.now();

    Message newMessage = Message(
      senderId: currentUserId, 
      senderEmail: currentUserEmail, 
      message: message,
      isPicture: isPicture, 
      timestamp: timestamp
    );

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

  Future<String> uploadImage(File imageFile) async {
    String fileName = const Uuid().v1();

    // Upload the image to Firebase Storage
    Reference storageRef = _storage.ref().child("chat_images").child("$fileName.jpg");
    UploadTask uploadTask = storageRef.putFile(imageFile);
    await uploadTask;

    // Get the image URL when the upload is complete
    return await storageRef.getDownloadURL();
  }
}