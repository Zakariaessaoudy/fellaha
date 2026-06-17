// lib/core/navigation/custom_bottom_nav_bar.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
      // Dans CustomBottomNavBar, remplace le Row par :
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = currentIndex == index;
          return Flexible( // ✅ Flexible au lieu de rien
            child: GestureDetector(
              onTap: () => onTap(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 8), // ✅ réduit padding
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
                      size: 22, // ✅ réduit taille icône
                    ),
                    const SizedBox(height: 3),
                    Text(
                      items[index]['label'] as String,
                      style: GoogleFonts.plusJakartaSans(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.55),
                        fontSize: 8, // ✅ réduit taille texte
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis, // ✅ coupe si trop long
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}