import 'package:shared_preferences/shared_preferences.dart';

/// Classe utilitaire pour gérer le stockage local avec SharedPreferences.
/// Utilisée pour sauvegarder des états simples (ex: onboarding vu ou non).
class LocalStorage {
  // Clé pour stocker l'état "onboarding vu"
  static const String _onboardingSeenKey = 'onboarding_seen';

  /// Marque l'onboarding comme vu (appelé à la fin de l'onboarding)
  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingSeenKey, true);
  }

  /// Vérifie si l'onboarding a déjà été vu
  /// Retourne `true` si l'onboarding a été complété, `false` sinon.
  static Future<bool> isOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingSeenKey) ?? false;
  }

  /// (Optionnel) Supprime la clé de l'onboarding (pour les tests ou réinitialisation)
  static Future<void> clearOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_onboardingSeenKey);
  }
}