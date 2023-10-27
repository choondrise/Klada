// import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:device_info/device_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class AuthService extends ChangeNotifier{

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool isAdmin = false;

  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      checkIfAdmin(userCredential.user?.uid);
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  Future<UserCredential> signUpWithEmailAndPassword(String email, String password) async {
    UserCredential userCredential;
    
    try {
      userCredential = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }

    createUserInFirestore(userCredential.user?.uid, email);
    return userCredential;
  }

  Future<void> signOut() async {
    isAdmin = false;
    return await _firebaseAuth.signOut();
  }

  Future<void> createUserInFirestore(String? userId, String username) {
    final user = _firestore.collection('users').doc(userId);
    // final deviceId = getDeviceId();

    return user.set({
      'username': username,
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
    //'deviceId': deviceId
    });
  }

  void checkIfAdmin(userId) async {
    DocumentSnapshot documentSnapshot = await _firestore.collection('admins').doc(userId).get();
    isAdmin = documentSnapshot.exists;
  }

/*
  Future<String> getDeviceId() async {
    String deviceId = '';
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.androidId; // Unique Android ID
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor; // Unique iOS ID
    }

    return deviceId;
  }*/
}