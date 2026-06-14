import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color primary = Color(0xFF00450D);
  static const Color primaryContainer = Color(0xFF1B5E20);
  static const Color onPrimary = Colors.white;
  static const Color onPrimaryContainer = Color(0xFF90D689);
  static const Color inversePrimary = Color(0xFF91D78A);

  // Secondary palette
  static const Color secondary = Color(0xFF1B6D24);
  static const Color secondaryContainer = Color(0xFFA0F399);
  static const Color onSecondary = Colors.white;
  static const Color onSecondaryContainer = Color(0xFF217128);

  // Tertiary palette
  static const Color tertiary = Color(0xFF533400);
  static const Color tertiaryFixed = Color(0xFFFFDDB5);
  static const Color tertiaryFixedDim = Color(0xFFFFB957);
  static const Color onTertiaryFixed = Color(0xFF2A1800);

  // Surface palette
  static const Color surface = Color(0xFFF0FDF1);
  static const Color surfaceDim = Color(0xFFD0DDD2);
  static const Color surfaceBright = Color(0xFFF0FDF1);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFEAF7EB);
  static const Color surfaceContainer = Color(0xFFE4F1E5);
  static const Color surfaceContainerHigh = Color(0xFFDFECE0);
  static const Color surfaceContainerHighest = Color(0xFFD9E6DA);

  // On-surface
  static const Color onSurface = Color(0xFF131E17);
  static const Color onSurfaceVariant = Color(0xFF41493E);
  static const Color background = Color(0xFFF0FDF1);
  static const Color onBackground = Color(0xFF131E17);

  // Outline
  static const Color outline = Color(0xFF717A6D);
  static const Color outlineVariant = Color(0xFFC0C9BB);

  // Error
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onError = Colors.white;
}

class AppTextStyles {
  static const String fontHeadline = 'PlusJakartaSans';
  static const String fontBrand = 'Montserrat';
  static const String fontBody = 'WorkSans';

  static const TextStyle brandLogo = TextStyle(
    fontFamily: fontBrand,
    fontWeight: FontWeight.w900,
    fontSize: 18,
    letterSpacing: 2.0,
    color: AppColors.primary,
  );

  static const TextStyle headlineL = TextStyle(
    fontFamily: fontHeadline,
    fontWeight: FontWeight.w800,
    fontSize: 24,
    color: AppColors.primary,
  );

  static const TextStyle headlineM = TextStyle(
    fontFamily: fontHeadline,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.primary,
  );

  static const TextStyle headlineS = TextStyle(
    fontFamily: fontHeadline,
    fontWeight: FontWeight.w700,
    fontSize: 16,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyM = TextStyle(
    fontFamily: fontBody,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.onSurface,
  );

  static const TextStyle bodyS = TextStyle(
    fontFamily: fontBody,
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle labelUppercase = TextStyle(
    fontFamily: fontBody,
    fontWeight: FontWeight.w700,
    fontSize: 10,
    letterSpacing: 1.5,
    color: AppColors.onSurfaceVariant,
  );
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        onPrimary: AppColors.onPrimary,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondary: AppColors.onSecondary,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        error: AppColors.error,
        onError: AppColors.onError,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTextStyles.fontBody,
    );
  }
}