import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> checkLoginStatus() async {
    final token = StorageService.getToken();
    if (token != null) {
      final userId = StorageService.getUserId();
      final username = StorageService.getUsername();
      final role = StorageService.getRole();
      final fullName = StorageService.getFullName();

      if (userId != null && username != null && role != null) {
        _user = UserModel(
          id: userId,
          username: username,
          role: role,
          fullName: fullName ?? username,
        );
        notifyListeners();
      }
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.login(username, password);
      
      final token = response['token'];
      final userData = response['user'];
      
      _user = UserModel.fromJson(userData);
      await StorageService.saveLoginData(token: token, user: _user!);
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await StorageService.clearLoginData();
    _user = null;
    _error = null;
    notifyListeners();
  }
}
