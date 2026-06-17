import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';
  static const _emailKey = 'auth_email';
  static const _nameKey = 'auth_name';
  static const _userIdKey = 'auth_user_id';

  String? token;
  String? role;
  String? email;
  String? name;
  int? userId;

  bool get isAuthenticated => token != null && token!.isNotEmpty;
  bool get isFellah => role?.toUpperCase() == 'FELLAH';
  bool get isClient => role?.toUpperCase() == 'CLIENT';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(_tokenKey);
    role = prefs.getString(_roleKey);
    email = prefs.getString(_emailKey);
    name = prefs.getString(_nameKey);
    userId = prefs.getInt(_userIdKey);
  }

  Future<void> saveAuth(Map<String, dynamic> data) async {
    token = '${data['token'] ?? data['accessToken'] ?? ''}';
    role = _extractRole(data);
    email = '${data['email'] ?? data['user']?['email'] ?? ''}';
    name =
        '${data['nom'] ?? data['user']?['nom'] ?? data['user']?['fullName'] ?? ''}';
    userId = _asInt(data['userId'] ?? data['id'] ?? data['user']?['id']);

    if (token == null || token!.isEmpty) {
      throw Exception('Le backend n\'a pas retourné de token.');
    }
    if (role == null || role!.isEmpty) {
      throw Exception('Le backend n\'a pas retourné de rôle utilisateur.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token!);
    await prefs.setString(_roleKey, role!);
    await prefs.setString(_emailKey, email ?? '');
    await prefs.setString(_nameKey, name ?? '');
    if (userId != null) await prefs.setInt(_userIdKey, userId!);
  }

  Future<void> saveProfile(Map<String, dynamic> data) async {
    role = '${data['role'] ?? role ?? ''}'.toUpperCase();
    email = '${data['email'] ?? email ?? ''}';
    name = '${data['nom'] ?? data['fullName'] ?? name ?? ''}';
    userId = _asInt(data['id'] ?? userId);

    final prefs = await SharedPreferences.getInstance();
    if (role != null) await prefs.setString(_roleKey, role!);
    if (email != null) await prefs.setString(_emailKey, email!);
    if (name != null) await prefs.setString(_nameKey, name!);
    if (userId != null) await prefs.setInt(_userIdKey, userId!);
  }

  Future<void> clear() async {
    token = null;
    role = null;
    email = null;
    name = null;
    userId = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_userIdKey);
  }

  String _extractRole(Map<String, dynamic> data) {
    final direct = data['role'];
    final nested = data['user'];
    final nestedRole = nested is Map ? nested['role'] : null;
    return '${direct ?? nestedRole ?? ''}'.toUpperCase();
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value');
  }
}
