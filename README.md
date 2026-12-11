# Kladalytics

Kladalytics is a Croatian-language mobile app for a subscription-based community that shares sports betting analysis. Members follow live posts and weekly results, while administrators publish updates and manage invitations and memberships from the same Flutter app.

## What users can do

| Members | Administrators |
| --- | --- |
| Register with an invited email address and sign in with email and password. | Add and remove email invitations, and view registered members. |
| Read news and room feeds with text and images. The member interface opens the Diamond room for Premium subscribers. | Publish and delete posts in the news feed and rooms, and upload images from the device. |
| View weekly success rates and ratios in a statistics table, and read the community rules. | Add and remove weekly statistics and edit members' Basic or Premium tier and expiry date. |
| Opt into push notifications from the home screen. | Publish updates that trigger push notifications for members who opted in. |

## How it works

- **Sign-in and onboarding.** The app initializes Firebase and App Check at startup. The authentication service verifies email invitations before creating an account and uses Firestore profile records to decide which home screen to show. Provider exposes authentication state, and SharedPreferences stores account and tier information for the interface. [App entry point](lib/main.dart) · [Authentication service](lib/services/auth/auth_service.dart) · [Auth gate](lib/services/auth/auth_gate.dart)
- **Live content.** The member and admin feeds use the same Firestore message stream, ordered by timestamp. An image post uploads the file to Cloud Storage and writes its download URL into the message document. The weekly statistics screens also listen to Firestore, so members see changes when an administrator adds or removes a row. [Feed and image service](lib/services/chat_service.dart) · [Member statistics](lib/pages/user/stats.dart) · [Admin statistics](lib/pages/admin/admin_stats.dart)
- **Push delivery.** The mobile app stores a device token and notification preference on the member's profile. A Python Cloud Function reacts to new messages and sends Firebase Cloud Messaging notifications to opted-in members. The app displays foreground notifications through its local notifications plugin. [Mobile notification manager](lib/services/notification_manager.dart) · [Backend guide](functions/README.md)

## Repository map

| Path | Contents |
| --- | --- |
| [`lib/pages/user/`](lib/pages/user/) | Member navigation, news and room feeds, and weekly statistics |
| [`lib/pages/admin/`](lib/pages/admin/) | Content publishing, statistics editing, and membership administration |
| [`lib/services/`](lib/services/) | Authentication, Firestore and Storage access, notifications, and local preferences |
| [`lib/components/`](lib/components/) and [`lib/model/`](lib/model/) | Shared Flutter widgets and data models |
| [`functions/`](functions/README.md) | Firebase Cloud Functions and notification behavior |
| [`firebase.json`](firebase.json) and [`firestore.rules`](firestore.rules) | Firebase project layout, emulator settings, and Firestore rules |

## Local development

The [dependency lockfile](pubspec.lock) specifies Flutter `>=3.19.0` and Dart `>=3.3.0 <4.0.0`. Use the [Flutter installation guide](https://docs.flutter.dev/install) to set up the SDK and mobile tooling.

### Platform status

| Target | Status in this checkout |
| --- | --- |
| iOS | The [iOS runner](ios/) is checked in. Building it requires macOS and Xcode, plus Firebase configuration for the chosen bundle ID. |
| Android | Firebase options are checked in. Building requires restoring the Android runner because Git records `android/` as a submodule without a URL mapping. |
| Web and desktop | Flutter scaffolding is present. The [Firebase options](lib/firebase_options.dart) reject these targets at startup. |

### Configure a test project

1. Register the mobile app in a separate Firebase project. Generate that project's FlutterFire and native configuration, then set up email/password authentication, Firestore, Cloud Storage, and App Check. Use a device with Cloud Messaging configured to test member registration, which requests an FCM token for the new profile. [Firebase setup for Flutter](https://firebase.google.com/docs/flutter/setup)
2. Set up access rules for the test project. The [checked-in Firestore rules](firestore.rules) expired on November 26, 2024. The current sign-in and invitation flows query Firestore before Firebase Auth completes, and the app reads role and tier information to drive navigation. Review those flows alongside server-side authorization before using real accounts or data.
3. Use fictional accounts to try both roles. Create an email/password account in Firebase Auth and a corresponding Firestore document in `admins` whose `username` field matches that email.
4. With the mobile runner and Firebase configuration in place, run these commands from the repository root. Select the configured mobile device if Flutter prompts you.

   ```bash
   flutter doctor
   flutter pub get
   flutter devices
   flutter run
   ```

5. Sign in as the admin and add a member invitation in **Korisnici**. Sign out and register with the invited email to create a member profile on the Basic tier.

[Firebase configuration](firebase.json) defines the Firestore and Functions emulators. Running them alone leaves the Flutter app pointed at the Firebase project selected by its startup configuration. See the [backend guide](functions/README.md) for what the Functions emulator can cover.

### Verification

`flutter analyze` runs static checks once dependencies are installed. The checked-in [widget test](test/widget_test.dart) is Flutter's original counter test with the app-mounting line commented out, so it provides no coverage of Kladalytics.

For a manual smoke test, register an invited member, publish a text and an image post as an administrator, then confirm both appear in the member feed. Add a weekly statistics row, update the member to Premium, and sign back in as the member to check the statistics table and Diamond room. For push delivery, opt in on a configured mobile device before publishing a new post.
