import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:klada/services/snackbar_service.dart';
import 'package:klada/services/notification_manager.dart';
import 'dart:io';


class DatabaseManager extends ChangeNotifier{
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Map<String, bool> defaultNotificationSettings = {
    'room_1': true,
    'room_2': true,
    'room_3': false,
    'news': true,
    'rules': true
  };

  Future<void> createUserInFirestore(String? userId, String username, NotificationManager notificationManager) async {
    final user = _firestore.collection('users').doc(userId);
    String fcmToken = (await notificationManager.retrieveFCMToken()).toString();
    final deviceId = await getDeviceId();

    return await user.set({
      'username': username,
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
      'token': fcmToken,
      'notificationSettings': defaultNotificationSettings,
      'deviceId': deviceId,
      'subscription': 'basic'
    });
  }

  Future<void> setFieldForUsername(String username, String key, String value) async {
    // Reference to the users collection
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    try {
      // Query for the user document with the specified username
      QuerySnapshot querySnapshot = await users.where('username', isEqualTo: username).get();

      // Check if any documents were found
      if (querySnapshot.docs.isNotEmpty) {
        // Update the field for the first document found (assuming username is unique)
        DocumentReference userDocRef = querySnapshot.docs.first.reference;
        await userDocRef.update({key: value});
      } else {}
    } catch (e) {
      SnackbarService.showSnackbar("Error while trying to setup notifications. Please try again later.");
    }
  }

  Future<String?> getUserIdByUsername(String username) async {
    // Reference to the users collection
    CollectionReference users = FirebaseFirestore.instance.collection('users');

    try {
      // Query for the user document with the specified username
      QuerySnapshot querySnapshot = await users.where('username', isEqualTo: username).get();

      // Check if any documents were found
      if (querySnapshot.docs.isNotEmpty) {
        // Return the document ID of the first document found (assuming username is unique)
        return querySnapshot.docs.first.id;
      } else {
        // Username not found
        return null;
      }
    } catch (e) {
      // Error occurred
      return null;
    }
  }

  Future<Map<String, bool>> getNotificationSettings(String userId) async {
    try {
      final DocumentReference userRef = _firestore.collection('users').doc(userId);
      final DocumentSnapshot userSnapshot = await userRef.get();
      final Map<String, dynamic>? data = userSnapshot.data() as Map<String, dynamic>?;

      if (data == null) {
        return defaultNotificationSettings;
      }

      // Get existing notification settings or initialize an empty map
      final Map<String, bool> notificationSettings = data.containsKey('notificationSettings')
          ? Map<String, bool>.from(data['notificationSettings'])
          : {};
      
      return notificationSettings;
    } catch (e) {
      // Error occurred, return an empty map
      // print('Error getting notification settings: $e');
      return {};
    }
  }

  Future<void> setNotificationSettings(String userId, String room, bool value) async {
    try {
      final DocumentReference userRef = _firestore.collection('users').doc(userId);

      // Update the notification settings for the specified room directly in Firestore
      await userRef.update({
        'notificationSettings.$room': value,
      });
    } catch (e) {
      // Handle error
      // print('Error setting notification settings: $e');
    }
  }

  
  Future<String> getDeviceId() async {
    String deviceId = '';
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id; // Unique Android ID
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor!; // Unique iOS ID
    }

    return deviceId;
  }

  Future<bool> checkDeviceId(String username) async {
    String deviceId = await getDeviceId();

    try {
      // Access Firestore collection containing user data
      CollectionReference users = FirebaseFirestore.instance.collection('users');

      // Query for the user with the provided email
      QuerySnapshot querySnapshot = await users.where('username', isEqualTo: username).get();

      // Check if the user exists
      if (querySnapshot.docs.isNotEmpty) {
        // Retrieve the user document
        var userData = querySnapshot.docs.first.data() as Map<String, dynamic>;

        // Check if the stored deviceId matches the provided one
        return userData['deviceId'] == deviceId;
      } else {
        // User with the provided email does not exist
        return false;
      }
    } catch (e) {
      return false;
    }
  }
}