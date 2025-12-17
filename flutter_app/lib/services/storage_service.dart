import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class StorageService {
  static SharedPreferences? _prefs;
  
  static const String _keyToken = 'auth_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUsername = 'username';
  static const String _keyRole = 'user_role';
  static const String _keyFullName = 'full_name';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveLoginData({
    required String token,
    required UserModel user,
  }) async {
    await _prefs?.setString(_keyToken, token);
    await _prefs?.setInt(_keyUserId, user.id);
    await _prefs?.setString(_keyUsername, user.username);
    await _prefs?.setString(_keyRole, user.role);
    await _prefs?.setString(_keyFullName, user.fullName);
  }

  static String? getToken() => _prefs?.getString(_keyToken);
  static int? getUserId() => _prefs?.getInt(_keyUserId);
  static String? getUsername() => _prefs?.getString(_keyUsername);
  static String? getRole() => _prefs?.getString(_keyRole);
  static String? getFullName() => _prefs?.getString(_keyFullName);

  static Future<void> clearLoginData() async {
    await _prefs?.remove(_keyToken);
    await _prefs?.remove(_keyUserId);
    await _prefs?.remove(_keyUsername);
    await _prefs?.remove(_keyRole);
    await _prefs?.remove(_keyFullName);
  }

  // Aliases for auth_service compatibility
  static Future<void> saveToken(String token) async {
    await _prefs?.setString(_keyToken, token);
  }

  static Future<void> saveUser(dynamic user) async {
    // Handle both UserModel and Map<String, dynamic>
    late int id;
    late String username;
    late String role;
    String? fullName;

    if (user is UserModel) {
      id = user.id;
      username = user.username;
      role = user.role;
      fullName = user.fullName;
    } else if (user is Map<String, dynamic>) {
      id = user['id'];
      username = user['username'];
      role = user['role'];
      fullName = user['full_name'];
    }

    await _prefs?.setInt(_keyUserId, id);
    await _prefs?.setString(_keyUsername, username);
    await _prefs?.setString(_keyRole, role);
    if (fullName != null) await _prefs?.setString(_keyFullName, fullName);
  }

  static Future<void> clearAll() async => await clearLoginData();

  static Future<bool> isLoggedIn() async => getToken() != null;

  static Future<UserModel?> getUser() async {
    final userId = getUserId();
    final username = getUsername();
    final role = getRole();
    if (userId != null && username != null && role != null) {
      return UserModel(
        id: userId,
        username: username,
        role: role,
        fullName: getFullName() ?? username,
      );
    }
    return null;
  }
}