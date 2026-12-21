# NutriTrack

NutriTrack is a Flutter mobile application for tracking daily calories and body weight. It uses Firebase for authentication and real-time data storage, and integrates with the DummyJSON Recipes REST API for searching meal calories.

## Features

- **User Authentication (Firebase Auth):** Sign up, sign in, and sign out with email and password.
- **Daily Calorie Dashboard (Cloud Firestore):** Track daily calories against a customizable daily calorie goal with real-time updates and progress animation.
- **Live Food Search (DummyJSON Recipes API):** Search meals by name, view calories per serving and preparation time, and tap any meal to pre-fill the Log Meal form. Handles loading, empty results, timeout, and offline errors with a Retry button.
- **Weight Tracker (Cloud Firestore):** Log body weight entries with optional notes, view total weight change, and manage weight history in real time.
- **Profile & Goal Settings:** Update display name and daily calorie goal.
- **Real-Time Community Chat (Bonus):** Live group chat backed by Cloud Firestore with instant delivery and read receipts (`seenBy`).

## Project Structure

```
lib/
  main.dart
  models/
    user_profile.dart
    meal_entry.dart
    weight_entry.dart
    food_item.dart
    chat_message.dart
  services/
    auth_service.dart
    firestore_service.dart
    food_api_service.dart
  providers/
    auth_provider.dart
    nutrition_provider.dart
    food_search_provider.dart
  screens/
    login_screen.dart
    register_screen.dart
    home_shell.dart
    dashboard_screen.dart
    add_meal_screen.dart
    food_search_screen.dart
    weight_screen.dart
    chat_screen.dart
    profile_screen.dart
  widgets/
    calorie_progress_card.dart
    meal_tile.dart
    error_retry_view.dart
```

## Setup Instructions

1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```
2. Create a Firebase project in the Firebase Console and enable:
   - **Authentication** (Email/Password)
   - **Cloud Firestore** (with authenticated user security rules)
3. Place `google-services.json` inside `android/app/google-services.json`.
4. Run the app:
   ```bash
   flutter run
   ```
5. Build a release APK:
   ```bash
   flutter build apk --release
   ```

## External API

- **DummyJSON Recipes API:** `https://dummyjson.com/recipes/search?q=<query>` (no API key required).
