import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/demo_data.dart';
import '../data/models/user_model.dart';

class AuthService {
  // Use dynamically determined baseUrl based on platform
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000/api/users';
    if (Platform.isAndroid) return 'http://10.0.2.2:3000/api/users';
    return 'http://localhost:3000/api/users';
  }

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();
  
  bool get isAuthenticated => DemoData.currentUser.uid != 'user_001';

  // Attempt auto-login with SharedPreferences
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    if (token == null) return false;
    
    // In a real app we'd verify the token with the backend.
    final uid = prefs.getString('user_uid');
    final name = prefs.getString('user_name');
    final email = prefs.getString('user_email');
    
    if (uid != null && name != null) {
       DemoData.currentUser = UserModel(
          uid: uid,
          name: name,
          email: email ?? '',
          phone: '',
          createdAt: DateTime.now(),
          settings: UserSettings(),
          trustedContacts: [],
       );
       return true;
    }
    return false;
  }

  // Returns null on success, or an error message on failure
  Future<String?> login(String email, String password) async {
    return 'disabled';
  }

  // Returns null on success, or an error message on failure
  Future<String?> register(String name, String email, String password) async {
    return 'disabled';
  }

  void _processAuthResponse(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final userParams = data['user'];
        final token = data['token'];

        DemoData.currentUser = UserModel(
          uid: userParams['uid'],
          name: userParams['name'],
          email: userParams['email'],
          phone: userParams['phone'] ?? '',
          createdAt: DateTime.now(),
          settings: UserSettings(),
          trustedContacts: [], // Default empty or parse from array
        );

        _persistSession(token, userParams['uid'], userParams['name'], userParams['email']);
    }
  }

  Future<void> _persistSession(String token, String uid, String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_uid', uid);
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
  }

  Future<void> logout() async {
    DemoData.currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
