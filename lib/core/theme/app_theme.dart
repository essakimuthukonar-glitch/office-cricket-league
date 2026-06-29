import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand palette - deep cricket green + gold accent (think "premium scoreboard").
/// Change these two seed colors and the ENTIRE app re-themes itself thanks to
/// Material 3's ColorScheme.fromSeed.
class AppColors {
  AppColors._();
  static const Color primarySeed = Color(0xFF0B6E4F); // pitch green
  static const Color secondarySeed = Color(0xFFD4A017); // trophy gold
  static const Color error = Color(0xFFE53935);

  // Semantic colors used across scoring UI (Module 3) - defined once, used everywhere
  static const Color boundaryFour = Color(0xFF2E7D32);
  static const Color boundarySix = Color(0xFF8E24AA);
  static const Color wicketRed = Color(0xFFC62828);
  static const Color extraAmber = Color(0xFFF9A825);
  static const Color dotGrey = Color(0xFF757575);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primarySeed,
      secondary: AppColors.secondarySeed,
      brightness: brightness,
    );

    final textTheme = GoogleFonts.poppinsTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor:
          isDark ? const Color(0xFF0F1411) : const Color(0xFFF6F8F6),

      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        color: isDark ? const Color(0xFF1A211C) : Colors.white,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1A211C) : const Color(0xFFEFF3EF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),

      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF161C18) : Colors.white,
        indicatorColor: colorScheme.primary.withOpacity(0.15),
      ),

      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide.none,
        backgroundColor: isDark ? const Color(0xFF222B24) : const Color(0xFFE7EFE8),
      ),
    );
  }

  /// Reusable gradient for hero/scoreboard cards (the "premium" look from the spec).
  static LinearGradient scoreboardGradient(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [scheme.primary, scheme.primary.withOpacity(0.75)],
    );
  }
}
