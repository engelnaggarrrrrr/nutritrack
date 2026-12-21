# NutriTrack

Mobile Programming course project (Flutter & Dart) — Alexandria National University.

NutriTrack is a calorie and weight tracking app built with Flutter, Provider, Firebase (Authentication & Cloud Firestore), and the DummyJSON Recipes API.

## Features
- Sign up, sign in, and sign out using Firebase Authentication
- Daily calorie goal progress and today's logged meals (Cloud Firestore)
- Search online meals and calories from DummyJSON Recipes API with loading, empty, offline/timeout handling, and Retry
- Re-log previously saved meals directly from the Food API tab
- Track body weight history and weight change
- Real-time community chat with read receipts (`seenBy`)

## Running the App
1. Run `flutter pub get`
2. Enable **Email/Password Authentication** and **Cloud Firestore** in Firebase Console
3. Put `google-services.json` in `android/app/google-services.json`
4. Run `flutter run`
