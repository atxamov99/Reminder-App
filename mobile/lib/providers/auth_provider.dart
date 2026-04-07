import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _user;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get username => _user?['username'] ?? _user?['email'];

  Future<void> loadToken() async {
    final token = await ApiService.getToken();
    _isLoggedIn = token != null;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _error = null;
    try {
      final data = await ApiService.login(email, password);
      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      _error = data['message'] ?? 'Login xatoligi';
    } catch (e) {
      _error = 'Server bilan bog\'lanib bo\'lmadi';
    }
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
    _error = null;
    try {
      final data = await ApiService.register(name, email, password);
      if (data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      }
      _error = data['message'] ?? 'Ro\'yxatdan o\'tishda xatolik';
    } catch (e) {
      _error = 'Server bilan bog\'lanib bo\'lmadi';
    }
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _isLoggedIn = false;
    notifyListeners();
  }
}
