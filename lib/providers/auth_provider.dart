import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  StreamSubscription<User?>? _authSub;

  User? _user;
  UserProfile? _profile;
  bool _isLoading = false;
  bool _initializing = true;
  String? _errorMessage;

  AuthProvider({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService() {
    _authSub = _authService.authStateChanges.listen(_onAuthChanged);
  }

  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isInitializing => _initializing;
  bool get isLoggedIn => _user != null;
  String? get errorMessage => _errorMessage;

  Future<void> _onAuthChanged(User? firebaseUser) async {
    _user = firebaseUser;
    if (firebaseUser == null) {
      _profile = null;
      _initializing = false;
      notifyListeners();
      return;
    }

    try {
      final loaded = await _firestoreService.getUserProfile(firebaseUser.uid);
      _profile = loaded ??
          UserProfile(
            uid: firebaseUser.uid,
            name: firebaseUser.email?.split('@').first ?? 'User',
            email: firebaseUser.email ?? '',
          );
    } catch (_) {
      _profile = UserProfile(
        uid: firebaseUser.uid,
        name: firebaseUser.email?.split('@').first ?? 'User',
        email: firebaseUser.email ?? '',
      );
    }

    _initializing = false;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signIn(email: email, password: password);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Login failed. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required int dailyCalorieGoal,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await _authService.signUp(email: email, password: password);
      final newProfile = UserProfile(
        uid: cred.user!.uid,
        name: name.trim(),
        email: email.trim(),
        dailyCalorieGoal: dailyCalorieGoal,
      );
      await _firestoreService.saveUserProfile(newProfile);
      _profile = newProfile;

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _setLoading(false);
      return false;
    } catch (_) {
      _errorMessage = 'Could not create account. Please try again.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> updateGoal({
    required String name,
    required int dailyCalorieGoal,
  }) async {
    if (_profile == null) return;
    _setLoading(true);
    try {
      final updated = UserProfile(
        uid: _profile!.uid,
        name: name.trim(),
        email: _profile!.email,
        dailyCalorieGoal: dailyCalorieGoal,
      );
      await _firestoreService.saveUserProfile(updated);
      _profile = updated;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return 'Authentication error ($code).';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
