import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_radius.dart';
import 'app_spacing.dart';

// ╔══════════════════════════════════════════════════════════════════════╗
// ║  FELLah — ThemeData basé sur la palette officielle Terra Marroc     ║
// ║                                                                      ║
// ║  Règles du design system :                                           ║
// ║  • No-Line Rule : zéro bordure 1px — séparation par niveaux de fond ║
// ║  • Tonal layering : surface → containerLow → container → high       ║
// ║  • Glassmorphism : BackdropFilter blur sur nav + cart bar            ║
// ║  • Dark mode : ThemeMode.system                                      ║
// ╚══════════════════════════════════════════════════════════════════════╝

abstract class AppTheme {

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: _lightScheme,
        textTheme: _textTheme,
        scaffoldBackgroundColor: AppColors.surface,
        appBarTheme: _appBar,
        navigationBarTheme: _navigationBar,
        inputDecorationTheme: _inputDecoration,
        elevatedButtonTheme: _elevatedButton,
        outlinedButtonTheme: _outlinedButton,
        filledButtonTheme: _filledButton,
        chipTheme: _chip,
        //cardTheme: _card,
        bottomSheetTheme: _bottomSheet,
        // No-Line Rule — dividers invisibles
        dividerTheme: const DividerThemeData(color: Colors.transparent, space: 0),
        dividerColor: Colors.transparent,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: _darkScheme,
        textTheme: _textTheme,
        scaffoldBackgroundColor: AppColors.surfaceDark,
        appBarTheme: _appBar.copyWith(
          backgroundColor: AppColors.surfaceDark,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        dividerTheme: const DividerThemeData(color: Colors.transparent, space: 0),
        dividerColor: Colors.transparent,
      );

  // ── ColorScheme light ─────────────────────────────────────
  static const ColorScheme _lightScheme = ColorScheme(
    brightness:           Brightness.light,
    primary:              AppColors.primary,              // #1B5E20
    onPrimary:            AppColors.onPrimary,            // #FFFFFF
    primaryContainer:     AppColors.primaryContainer,     // #2E7D32
    onPrimaryContainer:   AppColors.onPrimaryContainer,   // #E8F5E9
    secondary:            AppColors.secondary,            // #2E7D32
    onSecondary:          AppColors.onSecondary,          // #FFFFFF
    secondaryContainer:   AppColors.secondaryContainer,   // #C8E6C9
    onSecondaryContainer: AppColors.onSecondaryContainer, // #1B5E20
    tertiary:             AppColors.tertiary,             // #F9A825
    onTertiary:           AppColors.onTertiary,           // #4A2800
    tertiaryContainer:    AppColors.tertiaryContainer,    // #FFECB3
    onTertiaryContainer:  AppColors.onTertiaryContainer,  // #7A4F00
    error:                AppColors.error,
    onError:              AppColors.onError,
    errorContainer:       AppColors.errorContainer,
    onErrorContainer:     AppColors.onErrorContainer,
    surface:              AppColors.surface,              // #E8F5E9
    onSurface:            AppColors.onSurface,            // #1A2B1B
    onSurfaceVariant:     AppColors.onSurfaceVariant,     // #3D5140
    outline:              AppColors.outline,              // #6B7D6C
    outlineVariant:       AppColors.outlineVariant,       // #B5C9B6
    inverseSurface:       AppColors.inverseSurface,
    onInverseSurface:     AppColors.inverseOnSurface,
    inversePrimary:       AppColors.inversePrimary,
    surfaceTint:          AppColors.secondary,
  );

  // ── ColorScheme dark ──────────────────────────────────────
  static const ColorScheme _darkScheme = ColorScheme(
    brightness:           Brightness.dark,
    primary:              AppColors.primaryDark,          // #81C784
    onPrimary:            Color(0xFF003909),
    primaryContainer:     AppColors.primary,
    onPrimaryContainer:   AppColors.onPrimaryContainer,
    secondary:            AppColors.secondaryDark,        // #A5D6A7
    onSecondary:          Color(0xFF003909),
    secondaryContainer:   AppColors.secondary,
    onSecondaryContainer: AppColors.secondaryContainer,
    tertiary:             AppColors.tertiary50,
    onTertiary:           AppColors.tertiary900,
    tertiaryContainer:    AppColors.tertiary,
    onTertiaryContainer:  AppColors.tertiary50,
    error:                Color(0xFFFFB4AB),
    onError:              Color(0xFF690005),
    errorContainer:       Color(0xFF93000A),
    onErrorContainer:     AppColors.errorContainer,
    surface:              AppColors.surfaceDark,
    onSurface:            AppColors.onSurfaceDark,
    onSurfaceVariant:     AppColors.outlineVariant,
    outline:              AppColors.onSurfaceVariant,
    outlineVariant:       Color(0xFF3D5140),
    inverseSurface:       AppColors.surface,
    onInverseSurface:     AppColors.inverseSurface,
    inversePrimary:       AppColors.primary,
    surfaceTint:          AppColors.primaryDark,
  );

  // ── TextTheme ─────────────────────────────────────────────
  static TextTheme get _textTheme => TextTheme(
        displayLarge:   AppTextStyles.displayLarge,
        displayMedium:  AppTextStyles.displayMedium,
        displaySmall:   AppTextStyles.headlineLarge,
        headlineLarge:  AppTextStyles.headlineLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        headlineSmall:  AppTextStyles.headlineSmall,
        titleLarge:     AppTextStyles.sectionTitle,
        titleMedium:    AppTextStyles.titleMedium,
        titleSmall:     AppTextStyles.titleSmall,
        bodyLarge:      AppTextStyles.bodyLarge,
        bodyMedium:     AppTextStyles.bodyMedium,
        bodySmall:      AppTextStyles.bodySmall,
        labelLarge:     AppTextStyles.chipLabel,
        labelMedium:    AppTextStyles.navLabel,
        labelSmall:     AppTextStyles.caption,
      );

  // ── AppBar ────────────────────────────────────────────────
  // sticky + bg-surface/90 + backdrop-blur dans les HTML
  static AppBarTheme get _appBar => const AppBarTheme(
        backgroundColor:       AppColors.surface,
        surfaceTintColor:      Colors.transparent,
        elevation:             0,
        scrolledUnderElevation: 0,
        centerTitle:           false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor:             Colors.transparent,
          statusBarIconBrightness:    Brightness.dark,
          statusBarBrightness:        Brightness.light,
        ),
      );

  // ── NavigationBar ─────────────────────────────────────────
  // bg-primary-container (secondary) rounded-t-2xl
  // item actif : bg-primary (primary) rounded-xl texte blanc
  // item inactif : texte onSurfaceVariant
  static NavigationBarThemeData get _navigationBar => NavigationBarThemeData(
        backgroundColor: Colors.transparent, // géré par BottomNavBar widget (BackdropFilter)
        indicatorColor: AppColors.primary,
        indicatorShape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.onPrimary, size: 24);
          }
          return const IconThemeData(color: AppColors.onSurfaceVariant, size: 24);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppTextStyles.navLabelActive;
          return AppTextStyles.navLabel;
        }),
        elevation: 0,
        height: AppSpacing.bottomNavH,
      );

  // ── InputDecoration ───────────────────────────────────────
  // bg-surface-container-high / rounded-xl / focus ring primary
  // Règle design : fond uniquement, zéro bordure sauf focus
  static InputDecorationTheme get _inputDecoration => InputDecorationTheme(
        filled:     true,
        fillColor:  AppColors.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical:   AppSpacing.md,
        ),
        hintStyle: AppTextStyles.inputHint,
      );

  // ── ElevatedButton — Primary ──────────────────────────────
  // Bouton "Primary" dans l'image : fond #1B5E20 texte blanc rounded-full
  static ElevatedButtonThemeData get _elevatedButton => ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.onPrimary,
          disabledBackgroundColor: AppColors.surfaceContainerHigh,
          minimumSize: const Size.fromHeight(AppSpacing.buttonH),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: AppTextStyles.buttonPrimary,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
        ),
      );

  // ── OutlinedButton — Outlined ─────────────────────────────
  // Bouton "Outlined" dans l'image : transparent + bordure #1B5E20
  static OutlinedButtonThemeData get _outlinedButton => OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(AppSpacing.buttonH),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          textStyle: AppTextStyles.buttonOutlined,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2l),
        ),
      );

  // ── FilledButton — Secondary ──────────────────────────────
  // Bouton "Secondary" dans l'image : fond #2E7D32 texte blanc
  static FilledButtonThemeData get _filledButton => FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.secondary,
          foregroundColor: AppColors.onSecondary,
          minimumSize: const Size.fromHeight(AppSpacing.buttonH),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
          elevation: 0,
          textStyle: AppTextStyles.buttonSecondary,
        ),
      );

  // ── Chip ──────────────────────────────────────────────────
  // rounded-full + bg-surfaceContainerLow / selected: bg-primary
  static ChipThemeData get _chip => ChipThemeData(
        backgroundColor: AppColors.surfaceContainerLow,
        selectedColor:   AppColors.primary,
        labelStyle:      AppTextStyles.chipLabel,
        secondaryLabelStyle: AppTextStyles.chipLabelActive,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical:   AppSpacing.xs,
        ),
        elevation:      0,
        pressElevation: 0,
      );

  // ── Card ──────────────────────────────────────────────────
  // rounded-xl bg-surfaceContainerLow elevation 0 (No-Line Rule)
  static CardTheme get _card => CardTheme(
        color:            AppColors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation:        0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.card),
        margin: EdgeInsets.zero,
      );

  // ── BottomSheet ───────────────────────────────────────────
  // rounded-t-2xl bg-surface (rating modal)
  static BottomSheetThemeData get _bottomSheet => BottomSheetThemeData(
        backgroundColor:  AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation:        0,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.bottomSheet),
        showDragHandle:   true,
        dragHandleColor:  AppColors.outlineVariant,
      );
}
