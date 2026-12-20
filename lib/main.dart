import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/food_search_provider.dart';
import 'providers/nutrition_provider.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? firebaseError;
  try {
    await Firebase.initializeApp();
  } catch (e) {
    firebaseError = e.toString();
  }

  runApp(NutriTrackApp(firebaseInitError: firebaseError));
}

class NutriTrackApp extends StatelessWidget {
  final String? firebaseInitError;

  const NutriTrackApp({super.key, this.firebaseInitError});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2E7D32),
      ),
      useMaterial3: true,
    );

    if (firebaseInitError != null) {
      return MaterialApp(
        title: 'NutriTrack',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: _FirebaseSetupNotice(errorText: firebaseInitError!),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NutritionProvider>(
          create: (_) => NutritionProvider(),
          update: (_, auth, nutrition) {
            final provider = nutrition ?? NutritionProvider();
            provider.bindUser(auth.user?.uid);
            return provider;
          },
        ),
        ChangeNotifierProvider<FoodSearchProvider>(
          create: (_) => FoodSearchProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'NutriTrack',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (auth.isLoggedIn) {
      return const HomeShell();
    }

    return const LoginScreen();
  }
}

class _FirebaseSetupNotice extends StatelessWidget {
  final String errorText;

  const _FirebaseSetupNotice({required this.errorText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NutriTrack Setup')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 56, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'Firebase is not configured yet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Add google-services.json inside android/app/ or run '
                '"flutterfire configure" to connect your Firebase project.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                errorText,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
