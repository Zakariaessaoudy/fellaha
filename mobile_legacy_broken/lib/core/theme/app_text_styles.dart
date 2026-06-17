import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

// ╔══════════════════════════════════════════════════════════════════════╗
// ║  FELLah — Typographie Terra Marroc                                   ║
// ║  Source : image design system Stitch                                 ║
// ║                                                                      ║
// ║  Headline  →  Plus Jakarta Sans  (titres, labels)                   ║
// ║  Body      →  Work Sans          (corps, descriptions)              ║
// ║  Label     →  Work Sans          (nav, chips, badges)               ║
// ║  Brand     →  Montserrat Bold    (logo FELLah)                      ║
// ╚══════════════════════════════════════════════════════════════════════╝

abstract class AppTextStyles {

  // ────────────────────────────────────────────────────────────
  // BRAND — Montserrat  (logo FELLah uniquement)
  // ────────────────────────────────────────────────────────────

  /// Logo "FELLah" dans la TopAppBar
  static TextStyle get logo => GoogleFonts.montserrat(
        fontWeight: FontWeight.w800,
        fontSize: 20,
        letterSpacing: -0.5,
        color: AppColors.primary,
      );

  static TextStyle get logoOnDark => GoogleFonts.montserrat(
        fontWeight: FontWeight.w800,
        fontSize: 20,
        letterSpacing: -0.5,
        color: AppColors.onPrimary,
      );

  // ────────────────────────────────────────────────────────────
  // HEADLINE — Plus Jakarta Sans
  // ────────────────────────────────────────────────────────────

  static TextStyle get displayLarge => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 28,
        height: 1.2,
        color: AppColors.onSurface,
      );

  static TextStyle get displayMedium => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 24,
        height: 1.25,
        color: AppColors.onSurface,
      );

  /// Titres principaux des écrans — texte grand "Aa" visible dans l'image
  static TextStyle get headlineLarge => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 22,
        height: 1.3,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineMedium => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.35,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineSmall => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.4,
        color: AppColors.onSurface,
      );

  // Titres sections — font-montserrat font-semibold dans les HTML
  static TextStyle get sectionTitle => GoogleFonts.montserrat(
        fontWeight: FontWeight.w600,
        fontSize: 18,
        color: AppColors.onSurface,
      );

  static TextStyle get titleMedium => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 1.4,
        color: AppColors.onSurface,
      );

  static TextStyle get titleSmall => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w500,
        fontSize: 13,
        height: 1.4,
        color: AppColors.onSurface,
      );

  // ────────────────────────────────────────────────────────────
  // BODY — Work Sans  ("Aa" medium dans l'image)
  // ────────────────────────────────────────────────────────────

  static TextStyle get bodyLarge => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.5,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyMedium => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.5,
        color: AppColors.onSurface,
      );

  static TextStyle get bodySmall => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.5,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get bodyXSmall => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 11,
        height: 1.5,
        color: AppColors.onSurfaceVariant,
      );

  // ────────────────────────────────────────────────────────────
  // LABEL — Work Sans  ("Aa" small dans l'image)
  // ────────────────────────────────────────────────────────────

  /// Nav items label — 10px uppercase tracking (vu dans les HTML)
  static TextStyle get navLabel => GoogleFonts.workSans(
        fontWeight: FontWeight.w500,
        fontSize: 10,
        letterSpacing: 0.8,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get navLabelActive => GoogleFonts.workSans(
        fontWeight: FontWeight.w600,
        fontSize: 10,
        letterSpacing: 0.8,
        color: AppColors.onPrimary,
      );

  /// Chips, badges — 12px bold
  static TextStyle get chipLabel => GoogleFonts.workSans(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: AppColors.onSurface,
      );

  static TextStyle get chipLabelActive => GoogleFonts.workSans(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: AppColors.onPrimary,
      );

  // ────────────────────────────────────────────────────────────
  // BOUTONS  (Primary / Secondary / Inverted / Outlined dans l'image)
  // ────────────────────────────────────────────────────────────

  /// Bouton Primary — fond #1B5E20 texte blanc
  static TextStyle get buttonPrimary => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        letterSpacing: 0.2,
        color: AppColors.onPrimary,
      );

  /// Bouton Secondary — fond #2E7D32 texte blanc
  static TextStyle get buttonSecondary => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        letterSpacing: 0.2,
        color: AppColors.onSecondary,
      );

  /// Bouton Inverted — fond noir texte blanc (visible dans l'image)
  static TextStyle get buttonInverted => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: AppColors.onPrimary,
      );

  /// Bouton Outlined — transparent + bordure primary
  static TextStyle get buttonOutlined => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: AppColors.primary,
      );

  // ────────────────────────────────────────────────────────────
  // SPÉCIAUX  (prix, KPI, OTP, harvest)
  // ────────────────────────────────────────────────────────────

  /// Prix produit — tertiary ambre
  static TextStyle get price => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 18,
        color: AppColors.tertiary,
      );

  static TextStyle get priceLarge => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 22,
        color: AppColors.tertiary,
      );

  static TextStyle get priceSmall => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        color: AppColors.tertiary,
      );

  /// KPI valeur chiffre — dashboard agriculteur
  static TextStyle get kpiValue => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 30,
        color: AppColors.onSurface,
      );

  static TextStyle get kpiLabel => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: AppColors.onSurfaceVariant,
      );

  /// Champs OTP — 24px bold
  static TextStyle get otpDigit => GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        fontSize: 24,
        color: AppColors.onSurface,
      );

  /// HarvestChip date — 11px medium tertiary
  static TextStyle get harvestChip => GoogleFonts.workSans(
        fontWeight: FontWeight.w500,
        fontSize: 11,
        color: AppColors.onTertiaryContainer,
      );

  /// Input placeholder
  static TextStyle get inputHint => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: AppColors.outline,
      );

  /// Input text
  static TextStyle get inputText => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: AppColors.onSurface,
      );

  /// Caption / note
  static TextStyle get caption => GoogleFonts.workSans(
        fontWeight: FontWeight.w400,
        fontSize: 11,
        color: AppColors.onSurfaceVariant,
      );
}
