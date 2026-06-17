import 'package:flutter/material.dart';

/// FELLah — Border radius Terra Marroc
/// Extrait des classes rounded-* dans les 16 HTML :
///   rounded-full  → 999px  (chips, avatars, search, category icons)
///   rounded-xl    → 12px   (cards, boutons, inputs)
///   rounded-2xl   → 16px   (BottomNavBar top)
///   rounded-3xl   → 20px   (modals)
///   rounded-lg    → 8px    (éléments secondaires)
abstract class AppRadius {
  static const double sm   = 4.0;
  static const double md   = 8.0;   // rounded-lg
  static const double lg   = 12.0;  // rounded-xl — le plus utilisé
  static const double xl   = 16.0;  // rounded-2xl
  static const double x2l  = 20.0;  // rounded-3xl
  static const double full = 999.0; // rounded-full

  static BorderRadius get card        => BorderRadius.circular(lg);
  static BorderRadius get button      => BorderRadius.circular(full);
  static BorderRadius get chip        => BorderRadius.circular(full);
  static BorderRadius get input       => BorderRadius.circular(lg);
  static BorderRadius get searchInput => BorderRadius.circular(full);
  static BorderRadius get avatar      => BorderRadius.circular(full);
  static BorderRadius get badge       => BorderRadius.circular(full);
  static BorderRadius get bottomNav   => const BorderRadius.vertical(top: Radius.circular(xl));
  static BorderRadius get bottomSheet => const BorderRadius.vertical(top: Radius.circular(xl));
  static BorderRadius get modal       => const BorderRadius.vertical(top: Radius.circular(x2l));
  static BorderRadius get header      => const BorderRadius.vertical(bottom: Radius.circular(x2l));
}
