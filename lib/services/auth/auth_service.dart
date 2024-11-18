import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:klada/services/database_manager.dart';
import 'package:klada/services/notification_manager.dart';
import 'package:klada/services/shared_preferences_helper.dart';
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
  }

  User? get currentUser => _user;

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseManager databaseManager = DatabaseManager();

  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    UserCredential userCredential;
    await checkIfExistsAndAdmin(email);
    // bool deviceIdCheck = await databaseManager.checkDeviceId(email);

    if (prefs.getBool('isAdmin') != null && prefs.getBool('isAdmin')!) {
      userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } else if (prefs.getBool('userExists') != null && prefs.getBool('userExists')!) {
      userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
    } else {
      throw FirebaseAuthException(code: "Nemate pristup aplikaciji.");
    }

    prefs.setString('userId', userCredential.user!.uid);
    return userCredential;
  }

  Future<UserCredential> signUpWithEmailAndPassword(String email, String password) async {
    UserCredential userCredential;
    
    bool whitelisted = await checkIfWhitelisted(email);
    if (!whitelisted) {
      throw FirebaseAuthException(code: "Niste pretplaćeni na aplikaciju.");
    }

    userCredential = await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
    prefs.setBool('userExists', true);
    SharedPreferencesHelper().setString('userId', userCredential.user!.uid);

    final whitelist = _firestore.collection('whitelist');
    final snapshot = await whitelist.where('username', isEqualTo: email).get();
    final whitelistedDoc = snapshot.docs.first;
    final whitelistedRef = whitelist.doc(whitelistedDoc.id);
    whitelistedRef.delete();

    await databaseManager.createUserInFirestore(userCredential.user?.uid, email, notificationManager);
    return userCredential;
  }

  Future<void> signOut() async {
    DefaultCacheManager().emptyCache();
    prefs.setBool('isAdmin', false);
    return await _firebaseAuth.signOut();
  }

  Future<void> checkIfExistsAndAdmin(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('admins').where('username', isEqualTo: username).get();
    prefs.setBool('isAdmin', querySnapshot.size > 0);
    if (querySnapshot.size > 0) {
      return;
    }
    
    querySnapshot = await _firestore.collection('users').where('username', isEqualTo: username).get();
    prefs.setBool('userExists', querySnapshot.size > 0);

    if (querySnapshot.size == 0) {
      prefs.setString('subscription', 'basic');
      return;
    }


    DocumentSnapshot documentSnapshot = querySnapshot.docs.first;
    Map<String, dynamic> data = documentSnapshot.data() as Map<String, dynamic>;
    prefs.setString('subscription', data['subscription']);
  }

  Future<bool> checkIfWhitelisted(username) async {
    QuerySnapshot querySnapshot = await _firestore.collection('whitelist').where('username', isEqualTo: username).get();
    return querySnapshot.size == 1;
  }
}