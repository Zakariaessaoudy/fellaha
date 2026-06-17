// lib/core/services/auth_service.dart

import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

class AuthService {
  static const String _tokenKey = 'jwt_token';
  static const String _userKey = 'user_data';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> _saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_userKey);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<String?> currentUserRole() async {
    final user = await getUser();
    final nestedUser = user?['user'];
    final role = nestedUser is Map ? nestedUser['role'] : user?['role'];
    return role?.toString().toUpperCase();
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        '/api/auth/login',
        data: {'email': email, 'password': password},
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final token = data['accessToken'] ?? data['token'];
      if (token != null) {
        await saveToken(token as String);
        await _saveUser(data);
        return data;
      }
      throw Exception('Structure de réponse invalide (accessToken manquant)');
    } on DioException catch (e) {
      throw Exception(_apiError(e, 'Erreur de connexion'));
    }
  }

  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String nom,
    required String telephone,
    required String role,
  }) async {
    try {
      final response = await ApiClient.instance.post(
        '/api/auth/register',
        data: {
          'email': email,
          'password': password,
          'nom': nom,
          'telephone': telephone,
          'role': role,
        },
      );

      final data = Map<String, dynamic>.from(response.data as Map);
      final token = data['accessToken'] ?? data['token'];
      if (token != null) {
        await saveToken(token as String);
        await _saveUser(data);
      }
      return data;
    } on DioException catch (e) {
      throw Exception(_apiError(e, 'Erreur d\'inscription'));
    }
  }

  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Aucun jeton d\'authentification trouvé');
      }

      // L'intercepteur de l'ApiClient injecte automatiquement l'en-tête Authorization
      final response = await ApiClient.instance.get('/api/auth/profile');
      return response.data;
    } on DioException catch (e) {
      throw Exception(
        'Impossible de récupérer le profil (${e.response?.statusCode})',
      );
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    String? nom,
    String? localisation,
    String? description,
    String? photoUrl,
  }) async {
    try {
      final response = await ApiClient.instance.put(
        '/api/auth/profile',
        data: {
          if (nom != null) 'nom': nom,
          if (localisation != null) 'localisation': localisation,
          if (description != null) 'description': description,
          if (photoUrl != null) 'photoUrl': photoUrl,
        },
      );

      final data = response.data;
      final currentUser = await getUser() ?? {};
      await _saveUser({...currentUser, ...data});
      return data;
    } on DioException catch (e) {
      throw Exception(_apiError(e, 'Erreur de mise à jour'));
    }
  }

  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.instance.post(
        '/api/auth/change-password',
        data: {'oldPassword': oldPassword, 'newPassword': newPassword},
      );
    } on DioException catch (e) {
      throw Exception(_apiError(e, 'Erreur changement mot de passe'));
    }
  }

  static Future<void> refreshToken() async {
    try {
      final response = await ApiClient.instance.post('/api/auth/refresh-token');
      final data = response.data;
      await saveToken(data['accessToken'] ?? data['token']);
    } on DioException catch (_) {
      await logout();
      throw Exception('Session expirée, veuillez vous reconnecter');
    }
  }

  static String _apiError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map) {
      return '${data['message'] ?? data['error'] ?? fallback}';
    }
    if (data is String && data.isNotEmpty) return data;
    return fallback;
  }

  static Future<void> logout() async {
    try {
      await ApiClient.instance.post('/api/auth/logout');
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
