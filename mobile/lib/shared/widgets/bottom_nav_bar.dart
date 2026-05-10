import 'package:flutter/material.dart';
import '../../core/theme/app_theme2.dart';

enum NavTab { marche, panier, tableau, profil }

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
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconFilled;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.iconFilled,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
              Icon(iconFilled, color: Colors.white, size: 22),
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
            Icon(icon, color: AppColors.onSurface.withOpacity(0.5), size: 22),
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