
import 'package:flutter/material.dart';

class OnboardingDots extends StatelessWidget {
  const OnboardingDots({
    super.key,
    required this.count,
    required this.current,
  });

  final int count;
  final int current;

  // Couleurs extraites des HTML
  static const Color _activeDot   = Color(0xFF1B5E20); // primary-container
  static const Color _inactiveDot = Color(0xFFE0E0E0); // #E0E0E0 dans les HTML

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width:  isActive ? 24.0 : 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: isActive ? _activeDot : _inactiveDot,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}
