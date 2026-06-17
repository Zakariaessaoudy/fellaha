import 'package:flutter/foundation.dart';

import '../network/api_client.dart';
import '../services/fellah_api.dart';
import 'auth_session.dart';

class AuthController extends ChangeNotifier {
  AuthController(this.session);

  final AuthSession session;
  bool bootstrapping = true;
  bool busy = false;
  String? error;

  Future<void> bootstrap() async {
    bootstrapping = true;
    notifyListeners();
    try {
      if (session.isAuthenticated) {
        final profile = await FellahApi.instance.profile();
        await session.saveProfile({
          'id': profile.id,
          'nom': profile.name,
          'email': profile.email,
          'role': profile.role,
        });
      }
    } catch (_) {
      await session.clear();
    } finally {
      bootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    await _run(() async {
      final data = await FellahApi.instance.login(email, password);
      await session.saveAuth(data);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    await _run(() async {
      final data = await FellahApi.instance.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );
      await session.saveAuth(data);
    });
  }

  Future<void> logout() async {
    await FellahApi.instance.logout();
    await session.clear();
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = ApiClient.instance.errorMessage(e);
      rethrow;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
