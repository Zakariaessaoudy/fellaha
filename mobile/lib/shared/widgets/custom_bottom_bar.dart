// lib/core/navigation/custom_bottom_nav_bar.dart

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';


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
      {'icon': Icons.search,                'label': 'EXPLORER'},
      {'icon': Icons.shopping_cart_outlined,'label': 'PANIER'},
      {'icon': Icons.receipt_long_outlined, 'label': 'COMMANDES'},
      {'icon': Icons.person_outline,        'label': 'PROFIL'},
    ];

    return Container(
      // ✅ padding bottom = safe area (évite que les items soient cachés)
      padding: EdgeInsets.fromLTRB(
        16, 8, 16,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer, // #2E7D32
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
                    ? AppColors.primary   // #1B5E20 fond item actif
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    items[index]['icon'] as IconData,
                    color: isSelected
                        ? AppColors.onPrimary
                        : AppColors.onPrimary.withOpacity(0.55),
                    size: 24,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[index]['label'] as String,
                    style: (isSelected
                        ? AppTextStyles.navLabelActive
                        : AppTextStyles.navLabel)
                        .copyWith(
                      color: isSelected
                          ? AppColors.onPrimary
                          : AppColors.onPrimary.withOpacity(0.55),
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