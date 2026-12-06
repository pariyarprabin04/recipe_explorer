import 'package:flutter/material.dart';

/// The app's color palette. Change [brand] to give the whole app a new color.
class AppColors {
  // Main brand color: a warm "paprika" orange-red.
  static const Color brand = Color(0xFFC4532F);
  static const Color brandLight = Color(0xFFE5825F); // used in dark mode

  // Light mode
  static const Color cream = Color(0xFFFAF6F0); // page background
  static const Color card = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF221C18); // main text
  static const Color muted = Color(0xFF857A71); // secondary text

  // Dark mode
  static const Color night = Color(0xFF15110F);
  static const Color nightCard = Color(0xFF221D1A);
  static const Color nightInk = Color(0xFFF4EEE8);
  static const Color nightMuted = Color(0xFFA89D94);

  /// Soft background tints for the category cards.
  static const List<Color> tints = [
    Color(0xFFF6E3D7),
    Color(0xFFE8EEDC),
    Color(0xFFF7EBCF),
    Color(0xFFE3E9EF),
    Color(0xFFF1E1E6),
    Color(0xFFE6E1F0),
  ];
}

/// Spacing and corner sizes used everywhere, so the layout stays consistent.
class AppSizes {
  static const double gap = 16; // standard space between things
  static const double page = 20; // left/right padding of every screen
  static const double radius = 20; // corner radius of cards
}

/// Builds the light and dark [ThemeData] for the app.
class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color background = isDark ? AppColors.night : AppColors.cream;
    final Color surface = isDark ? AppColors.nightCard : AppColors.card;
    final Color text = isDark ? AppColors.nightInk : AppColors.ink;
    final Color muted = isDark ? AppColors.nightMuted : AppColors.muted;
    final Color primary = isDark ? AppColors.brandLight : AppColors.brand;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
    );

    // Typography: big, tight headings and calm body text.
    final TextTheme textTheme = TextTheme(
      displaySmall: TextStyle(
          fontSize: 34, fontWeight: FontWeight.w800, height: 1.1,
          letterSpacing: -1.0, color: text),
      headlineSmall: TextStyle(
          fontSize: 26, fontWeight: FontWeight.w800, height: 1.15,
          letterSpacing: -0.6, color: text),
      titleLarge: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3,
          color: text),
      titleMedium: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.1,
          color: text),
      titleSmall: TextStyle(
          fontSize: 14, fontWeight: FontWeight.w600, color: text),
      bodyLarge: TextStyle(fontSize: 16, height: 1.55, color: text),
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: muted),
      labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2,
          color: muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: 0.14),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final bool selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? primary : muted);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        side: BorderSide.none,
        labelStyle: TextStyle(
            color: text, fontWeight: FontWeight.w600, fontSize: 13),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.nightInk : AppColors.ink,
        contentTextStyle: TextStyle(color: isDark ? AppColors.ink : Colors.white),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      // Smooth fade/slide transition when opening a new screen on Android.
      // (iOS keeps its normal swipe-from-the-right transition.)
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      dividerColor: muted.withValues(alpha: 0.15),
    );
  }
}
