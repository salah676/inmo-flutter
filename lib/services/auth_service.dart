import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<User> login(String email, String password) async {
    final res = await _api.post(ApiConfig.login, body: {
      'email': email,
      'password': password,
    });
    await _api.setToken(res['token']);
    return User.fromJson(res['user']);
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final res = await _api.post(ApiConfig.register, body: {
      'name': name,
      'email': email,
      'password': password,
      if (phone != null) 'phone': phone,
    });
    await _api.setToken(res['token']);
    return User.fromJson(res['user']);
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiConfig.logout);
    } catch (_) {}
    await _api.setToken(null);
  }

  Future<User?> getCurrentUser() async {
    try {
      final token = await _api.token;
      if (token == null) return null;
      final res = await _api.get(ApiConfig.me);
      return User.fromJson(res['user'] ?? res);
    } catch (_) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    return await _api.token != null;
  }
}
