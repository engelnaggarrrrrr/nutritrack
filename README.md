# NutriTrack

NutriTrack is a Flutter mobile application for tracking daily calories, macronutrients, and body weight. It uses Firebase for authentication, real-time storage, and image uploads, and integrates with the Open Food Facts REST API for searching food nutrition values.

## Features

- **User Authentication (Firebase Auth):** Sign up, sign in, and sign out with email and password.
- **Daily Calorie & Macro Dashboard (Cloud Firestore):** Track daily calories, protein, carbs, and fat against a customizable daily calorie goal with real-time updates.
- **Live Food Search (Open Food Facts API):** Search real food items by name, view calories and macros per 100g, adjust serving size in grams, and log directly to today's meals. Handles loading, empty results, timeout, and offline errors with a Retry button.
- **Weight Tracker (Cloud Firestore):** Log body weight entries with optional notes, view total weight change, and monitor recent progress on a trend chart.
- **Meal & Profile Photos (Firebase Storage):** Upload optional meal photos and update the user profile picture.
- **Real-Time Community Chat (Bonus):** Live group chat backed by Cloud Firestore with instant delivery, meal image sharing, and read receipts (`seenBy`).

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
    storage_service.dart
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
    weight_chart.dart
    error_retry_view.dart
```

## Setup Instructions

1. Install Flutter dependencies:
   ```bash
   flutter pub get
   ```
2. Create a Firebase project in the Firebase Console and enable:
   - **Authentication** (Email/Password)
   - **Cloud Firestore**
   - **Firebase Storage**
3. Connect the app to your Firebase project:
   - For Android, download `google-services.json` and place it in `android/app/google-services.json` (also apply the Google Services plugin in Gradle), or run:
     ```bash
     flutterfire configure
     ```
4. Run the app:
   ```bash
   flutter run
   ```
5. Build a release APK:
   ```bash
   flutter build apk --release
   ```

## External API

- **Open Food Facts API:** `https://world.openfoodfacts.org/cgi/search.pl` (no API key required).
