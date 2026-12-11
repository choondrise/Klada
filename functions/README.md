# Firebase Cloud Functions

[Back to Kladalytics](../README.md)

This directory contains the Python backend for Kladalytics notifications. Firebase loads the functions from this directory, and the [pinned dependencies](requirements.txt) include the Firebase Functions SDK, Firebase Admin SDK, and Firestore client. The function initializes the Admin SDK with Application Default Credentials. [Firebase project configuration](../firebase.json) · [Function code](main.py)

## New-post notifications

1. An administrator publishes a text or image post. The Flutter app writes a message document under `messages/{roomName}/messages/{messageId}`, using a Cloud Storage download URL as the message value for image posts. [Client publishing code](../lib/services/chat_service.dart)
2. The Firestore document-created trigger, `send_notification`, uses the feed name in the notification title. For text posts it uses the message as the body. For image posts it uses a photo label.
3. The function reads `users` and sends a Firebase Cloud Messaging notification to each stored token whose profile has `notificationSettings` enabled. The audience is the same across feeds, with no membership-tier or room filter.

The trigger logs delivery errors. It sends messages one token at a time, and an exception during delivery stops the remaining sends for that invocation.

## Local verification

The [emulator configuration](../firebase.json) defines Functions on port `5001` and Firestore on port `8080`. Use a test project and synthetic Firestore documents to exercise the trigger. Testing notification delivery also requires a configured Firebase project and a test device token. The code calls the FCM Admin API directly, so the emulator configuration alone does not provide an offline push delivery test.

[The subscription expiry reminder](expiry_notifications.py) is a commented-out draft. The current backend sends notifications for new posts.
