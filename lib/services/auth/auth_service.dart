// import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:device_info/device_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier{

  final SharedPreferences prefs;

  AuthService({
    required this.prefs
  });

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    UserCredential userCredential;
    await checkIfAdmin(email);

    try {
      userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      // isAdmin = false;
      throw Exception(e.code);
    }

    return userCredential;
  }

  Future<UserCredential> signUpWithEmailAndPassword(String email, String password, String fcmToken) async {
    UserCredential userCredential;
    
    try {
      bool whitelisted = await checkIfWhitelisted(email);
      if (!whitelisted) {
        throw FirebaseAuthException(code: "Kolko para tolko muzike");
      }

      userCredential = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);

      final whitelist = _firestore.collection('whitelist');
      final snapshot = await whitelist.where('username', isEqualTo: email).get();
      final whitelistedDoc = snapshot.docs.first;
      final whitelistedRef = whitelist.doc(whitelistedDoc.id);
      whitelistedRef.delete();
      
    } on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }

    createUserInFirestore(userCredential.user?.uid, email, fcmToken);
    return userCredential;
  }

  Future<void> signOut() async {
    DefaultCacheManager().emptyCache();
    prefs.setBool('isAdmin', false);
    return await _firebaseAuth.signOut();
  }

  Future<void> createUserInFirestore(String? userId, String username, String fcmToken) {
    final user = _firestore.collection('users').doc(userId);
    // final deviceId = getDeviceId();

    return user.set({
      'username': username,
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
      'token': fcmToken
    //'deviceId': deviceId
    });
  }

  Future<void> checkIfAdmin(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('admins').where('username', isEqualTo: username).get();
    prefs.setBool('isAdmin', querySnapshot.size > 0);
  }

  Future<bool> checkIfWhitelisted(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('whitelist').where('username', isEqualTo: username).get();
    return querySnapshot.size == 1;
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