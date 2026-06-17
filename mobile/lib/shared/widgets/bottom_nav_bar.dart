import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme2.dart';
import '../../core/providers/sample_provider.dart';
import '../../core/router/app_router.dart';

enum NavTab { marche, panier, tableau, profil }

void navigateFellahTab(BuildContext context, NavTab tab) {
  final route = switch (tab) {
    NavTab.marche => AppRouter.myProducts,
    NavTab.panier => AppRouter.cart,
    NavTab.tableau => AppRouter.farmerDashboard,
    NavTab.profil => AppRouter.farmerProfile,
  };

  final current = ModalRoute.of(context)?.settings.name;
  if (current == route) return;

  Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
}

class FellahBottomNavBar extends StatelessWidget {
  final NavTab activeTab;
  final void Function(NavTab tab) onTabSelected;

  const FellahBottomNavBar({
    super.key,
    required this.activeTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cartCount = _safeCartCount(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.92),
        border: const Border(
          top: BorderSide(color: Color(0x1A1B5E20), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.storefront_outlined,
                iconFilled: Icons.storefront,
                label: 'Marché',
                isActive: activeTab == NavTab.marche,
                onTap: () => onTabSelected(NavTab.marche),
              ),
              _NavItem(
                icon: Icons.shopping_cart_outlined,
                iconFilled: Icons.shopping_cart,
                label: 'Panier',
                isActive: activeTab == NavTab.panier,
                onTap: () => onTabSelected(NavTab.panier),
                badgeCount: cartCount,
              ),
              _NavItem(
                icon: Icons.dashboard_outlined,
                iconFilled: Icons.dashboard,
                label: 'Tableau',
                isActive: activeTab == NavTab.tableau,
                onTap: () => onTabSelected(NavTab.tableau),
              ),
              _NavItem(
                icon: Icons.person_outline,
                iconFilled: Icons.person,
                label: 'Profil',
                isActive: activeTab == NavTab.profil,
                onTap: () => onTabSelected(NavTab.profil),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _safeCartCount(BuildContext context) {
    try {
      return context.watch<SampleProvider>().cartCount;
    } on ProviderNotFoundException {
      return 0;
    }
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconFilled;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavItem({
    required this.icon,
    required this.iconFilled,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    Widget buildIcon(IconData i, Color color) {
      if (badgeCount > 0) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(i, color: color, size: 22),
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                child: Center(
                  child: Text(
                    badgeCount > 99 ? '99+' : badgeCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }

      return Icon(i, color: color, size: 22);
    }

    if (isActive) {
      return GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              buildIcon(iconFilled, Colors.white),
              const SizedBox(height: 4),
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildIcon(icon, AppColors.onSurface.withOpacity(0.5)),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontWeight: FontWeight.w600,
                fontSize: 10,
                letterSpacing: 1.2,
                color: AppColors.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
