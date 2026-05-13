

import 'package:flutter/material.dart';
import 'features/client/screens/cart_screen.dart';

import 'features/client/screens/commande_screen.dart';
import 'features/client/screens/explore_screen.dart';
import 'features/client/screens/profil_screen.dart';

void main() {
  runApp(const FellahApp());
}

class FellahApp extends StatelessWidget {
  const FellahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FELLah',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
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

  // ✅ Pages créées une seule fois dans initState via late
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      ExploreScreen(
        onProduct: (p) => setState(() => _currentIndex = 1),
        onTabChange: (i) => setState(() => _currentIndex = i),
      ),                        // 0 : EXPLORER
      const CartScreen(),       // 1 : PANIER
      const CommandesScreen(),  // 2 : COMMANDES
      const ProfilScreen(),     // 3 : PROFIL
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

// ── BOTTOM NAV BAR ────────────────────────────────────────────────────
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
      {'icon': Icons.search,                 'label': 'EXPLORER'},
      {'icon': Icons.shopping_cart_outlined, 'label': 'PANIER'},
      {'icon': Icons.receipt_long_outlined,  'label': 'COMMANDES'},
      {'icon': Icons.person_outline,         'label': 'PROFIL'},
    ];

    return Container(
      padding: EdgeInsets.fromLTRB(
        16, 8, 16,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1B5E20),
        borderRadius: BorderRadius.only(
          topLeft:  Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return GestureDetector(
            onTap: () => onTap(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF00450D)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[index]['icon'] as IconData,
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.55),
                    size: 24,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[index]['label'] as String,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withOpacity(0.55),
                      fontSize: 9,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}