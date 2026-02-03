import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _token;
  final ApiService _apiService = ApiService();

  AuthStatus get status => _status;
  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isAdmin => _user?.role == 'admin';

  AuthProvider() {
    _initAuth();
  }

  Future<void> _initAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(Constants.tokenKey);
      final userJson = prefs.getString(Constants.userKey);

      if (_token != null && _token!.isNotEmpty) {
        if (userJson != null) {
          _status = AuthStatus.authenticated;
          _user = User.fromJson(json.decode(userJson)); 
          // Verify token/get fresh data
          await fetchUser();
        } else {
          await fetchUser();
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      debugPrint('Init Auth Error: $e');
      _logout();
    }
    notifyListeners();
  }

  Future<void> fetchUser() async {
    try {
      debugPrint('Fetching user data...');
      final response = await _apiService.getMe();
      if (response.statusCode == 200) {
        debugPrint('User data fetched successfully: ${response.data['data']}');
        _user = User.fromJson(response.data['data']);
        _status = AuthStatus.authenticated;
      } else {
        debugPrint('Fetch user failed with status: ${response.statusCode}');
        _logout();
      }
    } catch (e) {
      debugPrint('Fetch user error: $e');
      _logout();
    }
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      debugPrint('Attempting login for: $email');
      final response = await _apiService.login(email, password);
      debugPrint('Login response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = response.data;
        debugPrint('Login success. Data keys: ${data.keys}');
        _token = data['token'];
        _user = User.fromJson(data['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(Constants.tokenKey, _token!);
        await prefs.setString(Constants.userKey, json.encode(_user!.toJson()));
        
        _status = AuthStatus.authenticated;
        notifyListeners();
        return null; // No error
      }
      return 'Login failed';
    } on DioException catch (e) {
      debugPrint('Login DioError: ${e.response?.statusCode} - ${e.response?.data}');
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } catch (e) {
      debugPrint('Login Error: $e');
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> register(String name, String email, String password, {String role = 'user'}) async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final response = await _apiService.register(name, email, password, role: role);
      
      if (response.statusCode == 201) {
        final data = response.data;
        _token = data['token'];
        _user = User.fromJson(data['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(Constants.tokenKey, _token!);
        await prefs.setString(Constants.userKey, json.encode(_user!.toJson()));
        
        _status = AuthStatus.authenticated;
        notifyListeners();
        return null;
      }
      return 'Registration failed';
    } on DioException catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return e.response?.data['message'] ?? e.message ?? 'An error occurred';
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _logout();
    notifyListeners();
  }

  Future<void> _logout() async {
    _user = null;
    _token = null;
    _status = AuthStatus.unauthenticated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(Constants.tokenKey);
    await prefs.remove(Constants.userKey);
  }
}
