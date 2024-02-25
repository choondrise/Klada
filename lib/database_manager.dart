import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:klada/notification/notification_manager.dart';

class DatabaseManager extends ChangeNotifier{
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUserInFirestore(String? userId, String username, NotificationManager notificationManager) {
    final user = _firestore.collection('users').doc(userId);
    String fcmToken = notificationManager.retrieveFCMToken().toString();
    // final deviceId = getDeviceId();

    return user.set({
      'username': username,
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
      'token': fcmToken
    //'deviceId': deviceId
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
    } catch (e) {}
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