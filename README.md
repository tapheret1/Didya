# Didya

A widget-first Flutter reminder app for Android and iOS. Didya supports shared
reminders, photo proof, completion history, and notifications.

## Local setup

1. Run `flutter pub get`.
2. Run `flutterfire configure` against your own Firebase project to generate
   `lib/firebase_options.dart`. Set up Authentication, Firestore and Storage.
3. Add your own `android/app/google-services.json` and
   `ios/Runner/GoogleService-Info.plist` as needed for your platform.
4. Run `flutter run`. Before using shared features, review the Firebase rules
   and configure Cloud Functions in your own project.

Run `flutter test` to check the app. This repository contains a retrospective
development history assembled from an existing snapshot. The assigned commit
dates describe the reconstructed timeline.
