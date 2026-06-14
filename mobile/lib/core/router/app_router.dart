import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// 🔹 Screens
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/phone_screen.dart';
import '../../features/auth/screens/role_selection_screen.dart';
import '../../features/client/screens/cart_screen.dart';
import '../../features/client/screens/commande_screen.dart';
import '../../features/client/screens/explore_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/client/screens/profil_screen.dart';
import '../../features/farmer/screens/add_product_screen.dart';
import '../../features/farmer/screens/dashboard.dart';
import '../../features/farmer/screens/famer_voir_profile.dart';
import '../../features/farmer/screens/farmer_profile.dart';
import '../../features/farmer/screens/my_products_screen.dart';
import '../../features/farmer/screens/order_detail_screen.dart';
import '../../features/farmer/screens/order_list_screen.dart';

// 🔹 Storage
import '../storage/local_storage.dart';

class AppRouter {
  static const String phone = '/phone';
  static const String otp = '/otp';
  static const String role = '/role';
  static const String farmerDashboard = '/farmer-dashboard';
  static const String cart = '/cart';
  static const String voirProfile = '/farmer-profile-details';
  static const String addProduct = '/add-product';
  static const String myProducts = '/my-products';
  static const String ordersList = '/farmer-orders';
  static const String orderDetail = '/farmer-order-detail';
  static const String farmerProfile = '/farmer-profile';

  static final Map<String, WidgetBuilder> materialRoutes = {
    phone: (_) => PhoneScreen(),
    otp: (_) => const OtpScreen(),
    role: (_) => const RoleSelectionScreen(),
    farmerDashboard: (_) => const FarmerDashboardScreen(),
    cart: (_) => const CartScreen(),
    voirProfile: (_) => const FarmerVoirProfileScreen(),
    addProduct: (_) => const AddProductScreen(),
    myProducts: (_) => const MyProductsScreen(),
    ordersList: (_) => const OrdersListScreen(),
    farmerProfile: (_) => const FarmerProfileScreen(),
    '/profile': (_) => const ProfilScreen(),
    '/orders': (_) => const CommandesScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == orderDetail) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => OrderDetailScreen(order: settings.arguments),
      );
    }
    return null;
  }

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
                case 0:
                  context.go('/home');
                  break;
                case 1:
                  context.go('/cart');
                  break;
                case 2:
                  context.go('/orders');
                  break;
                case 3:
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
      GoRoute(
        path: cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const CommandesScreen(),
      ),
      GoRoute(
        path: farmerDashboard,
        builder: (context, state) => const FarmerDashboardScreen(),
      ),
      GoRoute(
        path: addProduct,
        builder: (context, state) => const AddProductScreen(),
      ),
      GoRoute(
        path: myProducts,
        builder: (context, state) => const MyProductsScreen(),
      ),
      GoRoute(
        path: ordersList,
        builder: (context, state) => const OrdersListScreen(),
      ),
      GoRoute(
        path: farmerProfile,
        builder: (context, state) => const FarmerProfileScreen(),
      ),
      GoRoute(
        path: voirProfile,
        builder: (context, state) => const FarmerVoirProfileScreen(),
      ),
      GoRoute(
        path: orderDetail,
        builder: (context, state) => OrderDetailScreen(order: state.extra),
      ),
    ],
  );
}
