// import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:device_info/device_info.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:klada/database_manager.dart';
import 'package:klada/notification/notification_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier{

  final NotificationManager notificationManager = NotificationManager();
  final SharedPreferences prefs;
  User? _user;

  AuthService({required this.prefs}) {
    _firebaseAuth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
    notificationManager.initialize(this);
  }

  User? get currentUser => _user;

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseManager databaseManager = DatabaseManager();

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

  Future<UserCredential> signUpWithEmailAndPassword(String email, String password) async {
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

    databaseManager.createUserInFirestore(userCredential.user?.uid, email, notificationManager);
    return userCredential;
  }

  Future<void> signOut() async {
    DefaultCacheManager().emptyCache();
    prefs.setBool('isAdmin', false);
    return await _firebaseAuth.signOut();
  }

  Future<void> checkIfAdmin(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('admins').where('username', isEqualTo: username).get();
    prefs.setBool('isAdmin', querySnapshot.size > 0);
  }

  Future<bool> checkIfWhitelisted(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('whitelist').where('username', isEqualTo: username).get();
    return querySnapshot.size == 1;
  }

  Future<void> checkIfExists(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('users').where('username', isEqualTo: username).get();
    prefs.setBool('userExists', querySnapshot.size > 0);
  }

}