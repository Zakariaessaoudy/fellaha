// lib/core/navigation/main_container.dart

import 'package:flutter/material.dart';
import '../../features/client/screens/cart_screen.dart';

import '../../features/client/screens/commande_screen.dart';
import '../../features/client/screens/explore_screen.dart';
import '../../features/client/screens/profil_screen.dart';
import '../../main.dart';

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _selectedIndex = 0;

  // ✅ Les pages sont définies UNE SEULE FOIS dans initState
  // et non dans build() pour éviter la recréation à chaque rebuild
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ExploreScreen(
        onProduct: (p) => setState(() => _selectedIndex = 1),
        onTabChange: _onItemTapped,
      ),
      const CartScreen(),       // Index 1 : PANIER
      const CommandesScreen(),  // Index 2 : COMMANDES
      const ProfilScreen(),     // Index 3 : PROFIL
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}