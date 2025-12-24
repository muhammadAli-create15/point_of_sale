import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/store.dart';
import '../models/user.dart';
import '../services/api/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  User? _user;
  Store? _store;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  Store? get store => _store;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null) {
        _apiClient.setToken(token);
        await _loadUserData();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await ApiClient().post(
        '/api/v1/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = response.data['data'];
      final token = data['token'];

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      // Set token for future requests
      _apiClient.setToken(token);

      // Set user and store
      _user = User.fromJson(data['user']);
      _store = Store.fromJson(data['store']);
      _isAuthenticated = true;

      _error = null;
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      _isAuthenticated = false;
      print(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.logout();
    } catch (e) {
      // Ignore logout errors
    }

    _user = null;
    _store = null;
    _isAuthenticated = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');

    notifyListeners();
  }

  Future<void> _loadUserData() async {
    try {
      final response = await _apiClient.getCurrentUser();
      if (response.statusCode == 200) {
        final data = response.data['data'];
        _user = User.fromJson(data['user']);
        _store = Store.fromJson(data['store']);
        _isAuthenticated = true;
      }
    } catch (e) {
      _error = e.toString();
      _isAuthenticated = false;
    }
  }
}
