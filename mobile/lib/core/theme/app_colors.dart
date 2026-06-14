import 'package:flutter/material.dart';

// ╔══════════════════════════════════════════════════════════════════════╗
// ║  FELLah — Terra Marroc Design System                                ║
// ║  Source officielle : palette Stitch "Terra Marroc"                  ║
// ║                                                                      ║
// ║  Primary   #1B5E20   →  vert forêt profond                          ║
// ║  Secondary #2E7D32   →  vert moyen                                  ║
// ║  Tertiary  #F9A825   →  ambre / blé                                 ║
// ║  Neutral   #E8F5E9   →  surface claire                              ║
// ╚══════════════════════════════════════════════════════════════════════╝

abstract class AppColors {

  // ════════════════════════════════════════════════════════════
  // PRIMARY  —  vert forêt  #1B5E20
  // ════════════════════════════════════════════════════════════

  /// Couleur principale — boutons, icônes actives, highlights
  static const Color primary            = Color(0xFF1B5E20);

  /// Texte / icône sur fond primary
  static const Color onPrimary          = Color(0xFFFFFFFF);

  /// Fond des headers, AppBar, BottomNavBar
  static const Color primaryContainer   = Color(0xFF2E7D32); // secondary comme container

  /// Texte sur primaryContainer
  static const Color onPrimaryContainer = Color(0xFFE8F5E9); // neutral

  // Nuances primary (swatches visibles dans l'image)
  static const Color primary900         = Color(0xFF1B5E20); // le plus foncé — base
  static const Color primary800         = Color(0xFF256427);
  static const Color primary700         = Color(0xFF2E7D32); // = secondary
  static const Color primary600         = Color(0xFF388E3C);
  static const Color primary500         = Color(0xFF43A047);
  static const Color primary400         = Color(0xFF66BB6A);
  static const Color primary300         = Color(0xFF81C784);
  static const Color primary200         = Color(0xFFA5D6A7);
  static const Color primary100         = Color(0xFFC8E6C9);
  static const Color primary50          = Color(0xFFE8F5E9); // = neutral

  // ════════════════════════════════════════════════════════════
  // SECONDARY  —  vert moyen  #2E7D32
  // ════════════════════════════════════════════════════════════

  /// Éléments actionnables secondaires, liens, selected states
  static const Color secondary            = Color(0xFF2E7D32);
  static const Color onSecondary          = Color(0xFFFFFFFF);
  static const Color secondaryContainer   = Color(0xFFC8E6C9); // primary100
  static const Color onSecondaryContainer = Color(0xFF1B5E20); // primary

  // ════════════════════════════════════════════════════════════
  // TERTIARY  —  ambre / blé  #F9A825
  // ════════════════════════════════════════════════════════════

  /// Accent chaud — badge prix, HarvestChip, highlights produit
  static const Color tertiary            = Color(0xFFF9A825);
  static const Color onTertiary          = Color(0xFF4A2800); // brun foncé pour lisibilité
  static const Color tertiaryContainer   = Color(0xFFFFECB3); // ambre très clair
  static const Color onTertiaryContainer = Color(0xFF7A4F00);

  // Nuances tertiary (swatches visibles dans l'image)
  static const Color tertiary900         = Color(0xFF4A2800);
  static const Color tertiary800         = Color(0xFF7A4F00);
  static const Color tertiary700         = Color(0xFFBF7B00);
  static const Color tertiary600         = Color(0xFFE69100);
  static const Color tertiary500         = Color(0xFFF9A825); // base
  static const Color tertiary400         = Color(0xFFFFB74D);
  static const Color tertiary300         = Color(0xFFFFCC80);
  static const Color tertiary200         = Color(0xFFFFE0B2);
  static const Color tertiary100         = Color(0xFFFFECB3);
  static const Color tertiary50          = Color(0xFFFFF8E1);

  // ════════════════════════════════════════════════════════════
  // NEUTRAL  —  surface claire  #E8F5E9
  // ════════════════════════════════════════════════════════════

  /// Fond principal des écrans
  static const Color surface                 = Color(0xFFE8F5E9); // neutral exact
  static const Color surfaceBright           = Color(0xFFF1F8F2);
  static const Color surfaceDim              = Color(0xFFCEDECF);
  static const Color onSurface             = Color(0xFF1A2B1B); // quasi-noir verdâtre
  static const Color onBackground           = Color(0xFF1A2B1B);
  static const Color background             = Color(0xFFE8F5E9);

  // Conteneurs (tonal layering — pas de bordures, séparation par fond)
  static const Color surfaceContainerLowest  = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow     = Color(0xFFEEF7EF);
  static const Color surfaceContainer        = Color(0xFFE8F5E9); // neutral = surface
  static const Color surfaceContainerHigh    = Color(0xFFDCEEDD);
  static const Color surfaceContainerHighest = Color(0xFFCFE5D0);

  // ════════════════════════════════════════════════════════════
  // ON-SURFACE  —  textes, icônes, outlines
  // ════════════════════════════════════════════════════════════

  static const Color onSurfaceVariant  = Color(0xFF3D5140); // gris-vert foncé
  static const Color outline           = Color(0xFF6B7D6C);
  static const Color border            = outline;
  static const Color outlineVariant    = Color(0xFFB5C9B6);
  static const Color inverseSurface    = Color(0xFF1F2E21);
  static const Color inverseOnSurface  = Color(0xFFE8F5E9);
  static const Color inversePrimary    = Color(0xFF81C784); // primary300

  // ════════════════════════════════════════════════════════════
  // ERROR
  // ════════════════════════════════════════════════════════════

  static const Color error             = Color(0xFFBA1A1A);
  static const Color onError           = Color(0xFFFFFFFF);
  static const Color errorContainer    = Color(0xFFFFDAD6);
  static const Color onErrorContainer  = Color(0xFF93000A);

  // ════════════════════════════════════════════════════════════
  // DARK MODE
  // ════════════════════════════════════════════════════════════

  static const Color surfaceDark       = Color(0xFF101510);
  static const Color onSurfaceDark     = Color(0xFFD8E8D9);
  static const Color primaryDark       = Color(0xFF81C784); // primary300 — lisible sur fond sombre
  static const Color secondaryDark     = Color(0xFFA5D6A7); // primary200

  // ════════════════════════════════════════════════════════════
  // GLASSMORPHISM  —  BottomNavBar, AddToCartBar
  // fond primary-container à 85% opacité
  // ════════════════════════════════════════════════════════════

  static const Color glassBackground   = Color(0xD92E7D32); // secondary 85%
  static const Color glassBorder       = Color(0x33FFFFFF);

  // ════════════════════════════════════════════════════════════
  // STATUS BADGES  —  états commandes
  // ════════════════════════════════════════════════════════════

  static const Color statusPendingBg    = Color(0xFFFFECB3); // tertiaryContainer
  static const Color statusPendingFg    = Color(0xFF7A4F00); // onTertiaryContainer
  static const Color statusConfirmedBg  = Color(0xFFC8E6C9); // secondaryContainer
  static const Color statusConfirmedFg  = Color(0xFF1B5E20); // primary
  static const Color statusDeliveredBg  = Color(0xFFE8F5E9); // neutral
  static const Color statusDeliveredFg  = Color(0xFF2E7D32); // secondary
  static const Color statusCancelledBg  = Color(0xFFFFDAD6); // errorContainer
  static const Color statusCancelledFg  = Color(0xFFBA1A1A); // error
}
