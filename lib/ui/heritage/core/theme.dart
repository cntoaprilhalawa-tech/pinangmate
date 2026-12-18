import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna resmi "PINANGMATE – PESONA MELAYU: MODERN HERITAGE".
class AppColors {
  AppColors._();

  static const Color emerald = Color(0xFF0B5D43); // Primary
  static const Color darkGreen = Color(0xFF063D2C); // Supporting
  static const Color deepNight = Color(0xFF032319);
  static const Color antiqueGold = Color(0xFFC59A3D); // Accent
  static const Color lightGold = Color(0xFFE5C56F);
  static const Color paleGold = Color(0xFFF6E7BE);
  static const Color warmIvory = Color(0xFFFBF5E6); // Background
  static const Color ivoryBorder = Color(0xFFE7DBC0);
  static const Color softEmerald = Color(0xFFE7F2EC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF1A2622);
  static const Color muted = Color(0xFF5D6A64);
  static const Color danger = Color(0xFFB33A3A);
  static const Color success = Color(0xFF1D7A58);
  static const Color amber = Color(0xFFD9822B);
  static const Color seaTeal = Color(0xFF137A73);
}

/// Helper transparansi bebas deprecation lintas versi Flutter 3.16 - 3.35+.
Color alphaColor(Color color, double opacity) {
  final int alpha = (opacity.clamp(0.0, 1.0) * 255).round();
  return color.withAlpha(alpha);
}

/// Tema global Material 3 dengan tipografi Playfair Display (serif) + Plus Jakarta Sans (body).
class AppTheme {
  AppTheme._();

  static TextStyle serif({
    double size = 20,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.darkGreen,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get lightTheme {
    final TextTheme bodyBase = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.darkGreen,
    );

    final TextTheme textTheme = bodyBase.copyWith(
      displayLarge: serif(size: 34, weight: FontWeight.w700, height: 1.15),
      displayMedium: serif(size: 28, weight: FontWeight.w700, height: 1.2),
      headlineMedium: serif(size: 22, weight: FontWeight.w700, height: 1.25),
      headlineSmall: serif(size: 19, weight: FontWeight.w700, height: 1.25),
      titleLarge: serif(size: 18, weight: FontWeight.w600, height: 1.3),
      titleMedium:
          sans(size: 15, weight: FontWeight.w700, color: AppColors.ink),
      titleSmall: sans(size: 13, weight: FontWeight.w600, color: AppColors.ink),
      bodyLarge: sans(size: 15, weight: FontWeight.w400, height: 1.5),
      bodyMedium: sans(size: 13.5, weight: FontWeight.w400, height: 1.45),
      bodySmall:
          sans(size: 12, weight: FontWeight.w400, color: AppColors.muted),
      labelLarge:
          sans(size: 14, weight: FontWeight.w600, color: AppColors.white),
      labelMedium:
          sans(size: 12, weight: FontWeight.w600, color: AppColors.darkGreen),
      labelSmall:
          sans(size: 11, weight: FontWeight.w600, color: AppColors.muted),
    );

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      secondary: AppColors.antiqueGold,
      onSecondary: AppColors.deepNight,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      error: AppColors.danger,
      onError: AppColors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.warmIvory,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.warmIvory,
        foregroundColor: AppColors.darkGreen,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: serif(
          size: 19,
          weight: FontWeight.w700,
          color: AppColors.darkGreen,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkGreen),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.emerald,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle:
              sans(size: 14, weight: FontWeight.w600, color: AppColors.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.emerald,
          side: const BorderSide(color: AppColors.antiqueGold, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle:
              sans(size: 14, weight: FontWeight.w600, color: AppColors.emerald),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.emerald,
          textStyle: sans(
              size: 13.5, weight: FontWeight.w600, color: AppColors.emerald),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: sans(size: 13.5, color: AppColors.muted),
        labelStyle: sans(
            size: 13.5, color: AppColors.darkGreen, weight: FontWeight.w500),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.ivoryBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.ivoryBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.emerald, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.emerald,
        side: const BorderSide(color: AppColors.ivoryBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: sans(
            size: 12.5, weight: FontWeight.w600, color: AppColors.darkGreen),
        secondaryLabelStyle:
            sans(size: 12.5, weight: FontWeight.w600, color: AppColors.white),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.ivoryBorder,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.darkGreen,
        contentTextStyle:
            sans(size: 13, color: AppColors.warmIvory, weight: FontWeight.w500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
