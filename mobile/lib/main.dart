import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/providers/sample_provider.dart';
import 'features/auth/screnns/login_screen.dart';
import 'features/auth/screnns/register_screen.dart';
import 'features/client/screens/cart_screen.dart';
import 'features/client/screens/commande_screen.dart';
import 'features/client/screens/explore_screen.dart';
import 'features/client/screens/profil_screen.dart';
import 'features/client/services/auth_service.dart';
import 'features/farmer/screens/dashboard.dart';
import 'core/router/app_router.dart';
import 'core/services/api_service.dart';
import 'core/services/backend_api_service.dart';
import 'core/services/mock_api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const useMocks = bool.fromEnvironment('DEV_MOCKS', defaultValue: false);
  ApiService.instance = useMocks ? MockApiService() : BackendApiService();
  final bool loggedIn = await AuthService.isLoggedIn();
  final String? userRole = loggedIn
      ? await AuthService.currentUserRole()
      : null;
  runApp(FellahApp(startLoggedIn: loggedIn, userRole: userRole));
}

class FellahApp extends StatelessWidget {
  final bool startLoggedIn;
  final String? userRole;
  const FellahApp({super.key, required this.startLoggedIn, this.userRole});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SampleProvider()..loadCart(),
      child: MaterialApp(
        title: 'FELLah',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        ),
        home: startLoggedIn
            ? (userRole == 'FELLAH'
                  ? const FarmerDashboardScreen()
                  : const MainNavigationScreen())
            : const LoginScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/home': (_) => const MainNavigationScreen(),
          ...AppRouter.materialRoutes,
        },
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      ExploreScreen(onTabChange: (i) => setState(() => _currentIndex = i)),
      const CartScreen(),
      const CommandesScreen(),
      const ProfilScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.search, 'label': 'EXPLORER'},
      {'icon': Icons.shopping_cart_outlined, 'label': 'PANIER'},
      {'icon': Icons.receipt_long_outlined, 'label': 'COMMANDES'},
      {'icon': Icons.person_outline, 'label': 'PROFIL'},
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1B5E20),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return GestureDetector(
            onTap: () => onTap(index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  items[index]['icon'] as IconData,
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                ),
                Text(
                  items[index]['label'] as String,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
