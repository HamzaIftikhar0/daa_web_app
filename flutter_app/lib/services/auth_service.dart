import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await ApiService.post(
        ApiConfig.login,
        {'email': email, 'password': password},
      );

      // Save token
      final token = response['access_token'];
      await StorageService.saveToken(token);

      // Save user data
      final user = UserModel.fromJson(response['user']);
      await StorageService.saveUser(user);

      return {'success': true, 'user': user};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      final response = await ApiService.post(ApiConfig.register, data);
      return {'success': true, 'message': response['message']};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await ApiService.get(ApiConfig.me);
      final user = UserModel.fromJson(response['user']);
      await StorageService.saveUser(user);
      return {'success': true, 'user': user};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await ApiService.post(
        ApiConfig.changePassword,
        {'old_password': oldPassword, 'new_password': newPassword},
      );
      return {'success': true, 'message': response['message']};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<void> logout() async {
    try {
      await ApiService.post(ApiConfig.logout, {});
    } catch (e) {
      // Ignore error, clear local data anyway
    }
    await StorageService.clearAll();
  }

  static Future<bool> isAuthenticated() async {
    return await StorageService.isLoggedIn();
  }

  static Future<UserModel?> getStoredUser() async {
    return await StorageService.getUser();
  }
}