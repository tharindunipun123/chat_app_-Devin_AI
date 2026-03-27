import 'package:flutter/material.dart';
import 'package:chat_app/models/user_model.dart';
import 'package:chat_app/services/api_service.dart';
import 'package:chat_app/services/socket_service.dart';
import 'package:chat_app/services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();
  final SocketService _socketService = SocketService();

  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _user != null;
  String? get error => _error;
  ApiService get apiService => _apiService;
  SocketService get socketService => _socketService;

  Future<void> tryAutoLogin() async {
    final token = await _storageService.getToken();
    final user = await _storageService.getUser();
    if (token != null && user != null) {
      _token = token;
      _user = user;
      _apiService.setToken(token);
      _socketService.connect(token);
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(name, email, password);
      if (response.containsKey('token')) {
        _token = response['token'] as String;
        _user = UserModel.fromJson(
            response['user'] as Map<String, dynamic>);
        _apiService.setToken(_token!);
        await _storageService.saveToken(_token!);
        await _storageService.saveUser(_user!);
        _socketService.connect(_token!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] as String? ?? 'Registration failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Network error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      if (response.containsKey('token')) {
        _token = response['token'] as String;
        _user = UserModel.fromJson(
            response['user'] as Map<String, dynamic>);
        _apiService.setToken(_token!);
        await _storageService.saveToken(_token!);
        await _storageService.saveUser(_user!);
        _socketService.connect(_token!);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response['message'] as String? ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Network error. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateProfile(String name) async {
    try {
      final response = await _apiService.updateProfile(name);
      if (response.containsKey('user')) {
        _user = UserModel.fromJson(
            response['user'] as Map<String, dynamic>);
        await _storageService.saveUser(_user!);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update profile';
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _socketService.disconnect();
    _token = null;
    _user = null;
    await _storageService.clearAll();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
