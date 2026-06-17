import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/user.dart';
import '../utils/app_constants.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get error => _error;

  Future<void> checkLoginStatus() async {
    _isLoggedIn = await ApiService.isLoggedIn();
    if (_isLoggedIn) {
      final userData = await ApiService.getUser();
      if (userData != null) {
        _user = User.fromJson(userData);
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(AppConstants.login, {
        'email': email,
        'password': password,
      });

      if (response.success && response.data != null) {
        await ApiService.saveToken(response.data['access_token']);
        await ApiService.saveUser(response.data['user']);
        _user = User.fromJson(response.data['user']);
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(AppConstants.register, {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      });

      if (response.success && response.data != null) {
        await ApiService.saveToken(response.data['access_token']);
        await ApiService.saveUser(response.data['user']);
        _user = User.fromJson(response.data['user']);
        _isLoggedIn = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchProfile() async {
    try {
      final response = await ApiService.get(AppConstants.profile);

      if (response.success && response.data != null) {
        _user = User.fromJson(response.data);
        await ApiService.saveUser(response.data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  Future<bool> updateProfile({String? name, String? phone, String? address}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.put(AppConstants.profile, {
        if (name != null) 'name': name,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
      });

      if (response.success && response.data != null) {
        _user = User.fromJson(response.data);
        await ApiService.saveUser(response.data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(AppConstants.changePassword, {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      });

      _isLoading = false;
      
      if (response.success) {
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.post(AppConstants.logout, {});
    } catch (_) {}
    
    await ApiService.logout();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
