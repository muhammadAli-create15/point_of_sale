import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  // ✅ REGISTER
  Future<User?> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required int storeId,
  }) async {
    final response = await _apiClient.register({
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': confirmPassword,
      'store_id': storeId,
    });

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data['data'];
      final token = data['token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      _apiClient.setToken(token);

      return User.fromJson(data['user']);
    } else {
      throw Exception('Registration failed: ${response.statusMessage}');
    }
  }

  // ✅ LOGIN
  Future<User?> login({
    required String email,
    required String password,
    required int storeId,
  }) async {
    final response = await _apiClient.login({
      'email': email,
      'password': password,
      'store_id': storeId,
    });

    if (response.statusCode == 200) {
      final data = response.data['data'];
      final token = data['token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      _apiClient.setToken(token);

      final user = User.fromJson(data['user']);
      return user;
    } else {
      throw Exception('Login failed: ${response.statusMessage}');
    }
  }

  // ✅ LOGOUT
  Future<void> logout() async {
    await _apiClient.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ✅ GET CURRENT USER
  Future<User?> getCurrentUser() async {
    final response = await _apiClient.getCurrentUser();
    if (response.statusCode == 200) {
      return User.fromJson(response.data['data']['user']);
    }
    return null;
  }

  // ✅ RESTORE SESSION (Auto-login)
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token != null) {
      _apiClient.setToken(token);
    }
  }
}
