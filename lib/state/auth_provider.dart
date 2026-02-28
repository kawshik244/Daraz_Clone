import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/fakestore_api.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {


  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _token;
  UserModel? _user;
  String? _errorMessage;

  // Getters expose private state (read-only from outside)
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get token => _token;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;

  // Check SharedPreferences on app startup (stay logged in across restarts)
  AuthProvider() {
    _checkStoredToken();
  }

  Future<void> _checkStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString('auth_token');
    if (storedToken != null) {
      _token = storedToken;
      _isLoggedIn = true;
      notifyListeners();
      // Load user profile after restoring session
      await _loadUserProfile();
    }
  }

  Future<void> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // UI rebuilds → shows loading spinner

    try {
      // Call API → get token
      _token = await FakeStoreApi.login(username, password);

      // Persist token so user stays logged in
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);

      _isLoggedIn = true;
      notifyListeners(); // UI rebuilds → navigates to HomeScreen

      // Fetch user profile in background (FakeStore: user ID 1 for test creds)
      await _loadUserProfile();
    } catch (e) {
      _errorMessage = 'Invalid username or password. Try: mor_2314 / 83r5^_';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      // FakeStore test account maps to user ID 1
      _user = await FakeStoreApi.getUser(1);
      notifyListeners();
    } catch (_) {
      // Silent fail — profile is non-critical
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _token = null;
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
