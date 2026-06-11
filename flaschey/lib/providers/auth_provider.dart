import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';

/// State global untuk user yang sedang login.
class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  bool _isLoading = false;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  /// Dipanggil saat splash screen untuk cek apakah token tersimpan masih valid.
  Future<bool> tryAutoLogin() async {
    final hasToken = await AuthService.instance.hasToken();
    if (!hasToken) return false;

    try {
      _currentUser = await AuthService.instance.me();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> login({required String login, required String password}) async {
    _setLoading(true);
    try {
      _currentUser = await AuthService.instance.login(login: login, password: password);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);
    try {
      _currentUser = await AuthService.instance.register(
        name: name,
        username: username,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    _currentUser = null;
    notifyListeners();
  }

  /// Refresh data user (mis. setelah update profile/avatar/streak).
  Future<void> refreshMe() async {
    try {
      _currentUser = await AuthService.instance.me();
      notifyListeners();
    } catch (_) {
      // abaikan, biarkan data lama tetap dipakai
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

/// Helper untuk menampilkan pesan error ApiException secara konsisten.
String apiErrorMessage(Object error) {
  if (error is ApiException) return error.message;
  return 'Terjadi kesalahan. Coba lagi.';
}
