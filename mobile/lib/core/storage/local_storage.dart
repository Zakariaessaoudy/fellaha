import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static const _key = 'onboarding_seen';

  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  // 🔹 VERSION SYNC (simple fallback)
  static bool isOnboardingSeenSync() {
    // ⚠️ temporaire (retourne false au début)
    // améliorable avec init global
    return false;
  }

  // 🔹 VERSION ASYNC (si tu veux mieux plus tard)
  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }
}