import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// 🔹 Screens
import '../../features/client/screens/explore_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/client/screens/profil_screen.dart';

// 🔹 Storage
import '../storage/local_storage.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/onboarding',

    // 🔁 REDIRECTION GLOBALE
    redirect: (context, state) {
      final seen = LocalStorage.isOnboardingSeenSync();
      // ⚠️ utilise une version sync (voir en bas)

      final isOnboarding = state.uri.path == '/onboarding';

      // 👉 Si onboarding jamais vu → forcer onboarding
      if (!seen && !isOnboarding) {
        return '/onboarding';
      }

      // 👉 Si déjà vu → skip onboarding
      if (seen && isOnboarding) {
        return '/profile';
      }

      return null;
    },

    routes: [
      // 🔹 ONBOARDING
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/explore',
        name: 'explore',
        builder: (context, state) {
          return ExploreScreen(
            onProduct: (product) {
              context.push('/product-detail', extra: product);
            },
            onTabChange: (tab) {
              switch (tab) {
                case 'home':
                  context.go('/home');
                  break;
                case 'cart':
                  context.go('/cart');
                  break;
                case 'orders':
                  context.go('/orders');
                  break;
                case 'profile':
                  context.go('/profile');
                  break;
              }
            },
          );
        },
      ),
      // 🔹 PROFILE (destination finale)
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilScreen(),
      ),
    ],
  );
}