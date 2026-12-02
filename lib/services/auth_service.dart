
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api/auth';
    }

    return 'http://10.0.2.2:5000/api/auth';
  }

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  // Get saved token
  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Get saved user information
  Future<Map<String, dynamic>?> getSavedUser() async {
    final userData = await _storage.read(key: _userKey);

    if (userData == null) return null;

    return jsonDecode(userData) as Map<String, dynamic>;
  }

  // Save authentication session
  Future<void> _saveSession(
    Map<String, dynamic> data,
  ) async {
    final token = data['token'];
    final user = data['user'];

    if (token == null || user == null) {
      throw Exception('Invalid server response');
    }

    await _storage.write(
      key: _tokenKey,
      value: token.toString(),
    );

    await _storage.write(
      key: _userKey,
      value: jsonEncode(user),
    );
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/register'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'name': name.trim(),
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      await _saveSession(data);
      return data;
    }

    throw Exception(
      data['message'] ?? 'Registration failed',
    );
  }

  // Login existing user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/login'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await _saveSession(data);
      return data;
    }

    throw Exception(
      data['message'] ?? 'Login failed',
    );
  }

  // Logout
  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

