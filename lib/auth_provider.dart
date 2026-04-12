import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  String? _token;
  bool _isLoading = false;

  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;


  Future<void> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final token = await _authService.login(username, password);

      _token = token;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('token');

    if (savedToken == null || savedToken.isEmpty) return;

    _token = savedToken;
    notifyListeners();
  }

  
 Future<void> logout() async {
  _token = null;

  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');

  notifyListeners();
}
}