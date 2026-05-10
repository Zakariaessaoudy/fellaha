import 'package:flutter/material.dart';
import 'package:mobile/features/farmer/screens/add_product_screen.dart';
import 'package:mobile/features/farmer/screens/dashboard.dart';
import 'package:mobile/features/farmer/screens/famer_voir_profile.dart';
import 'package:mobile/features/farmer/screens/farmer_profile.dart';
import 'package:mobile/features/farmer/screens/order_detail_screen.dart';
import 'package:mobile/features/farmer/screens/order_list_screen.dart';

// Auth screens
import '../../features/auth/screens/phone_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/role_selection_screen.dart';

// Farmer screens
import '../../features/farmer/screens/my_products_screen.dart';

class AppRouter {
  // ── Auth routes ──────────────────────────────────────────────────────────
  static const String phone = '/';
  static const String otp = '/otp';
  static const String role = '/role';

  // ── Farmer routes ────────────────────────────────────────────────────────
  static const String farmerDashboard = '/farmer/dashboard';
  static const String addProduct = '/farmer/add-product';
  static const String myProducts = '/farmer/my-products';
  static const String ordersList  = '/farmer/orders';
  static const String orderDetail = '/farmer/orders/detail';
  static const String farmerProfile   = '/farmer/profile';
  static const String voirProfile     = '/farmer/voir-profile';  
  static const String cart = '/cart';  
  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {

      // Auth
      case phone:
        return MaterialPageRoute(builder: (_) => PhoneScreen());

      case otp:
        return MaterialPageRoute(builder: (_) => const OtpScreen());

      case role:
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());

      // Farmer
      case farmerDashboard:
        return MaterialPageRoute(builder: (_) => const FarmerDashboardScreen());
      case addProduct:
        return MaterialPageRoute(builder: (_) => const AddProductScreen());
      case myProducts:
        return MaterialPageRoute(builder: (_) => const MyProductsScreen());
      case ordersList:
      return MaterialPageRoute(builder: (_) => const OrdersListScreen());
      case orderDetail:
      return MaterialPageRoute(builder: (_) => OrderDetailScreen(order: settings.arguments));
      case farmerProfile:
        return MaterialPageRoute(builder: (_) => const FarmerProfileScreen());
      case voirProfile:
        return MaterialPageRoute(builder: (_) => const FarmerVoirProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),    
          ),
        );
    }
  }
}

