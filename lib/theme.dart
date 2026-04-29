import 'package:flutter/material.dart';

/// Central theme file: updated with the new specific color palette.

// 1. Primary Green
const Color jungleGreen = Color(0xFF1C8965);
// 2. Dark Blue (Used for Main Text)
const Color royalNavy = Color(0xFF063D6C);
// 3. Deep Teal (Used for Subtext/Icons)
const Color deepTeal = Color(0xFF095866);
// 4. Pine Green (Used as a secondary shade)
const Color pineGreen = Color(0xFF0C796A);
// 5. Gold (Used for Accents)
const Color antiqueGold = Color(0xFFC0A951);

// Generated a generic light background because the provided palette
// is too dark to be used as a background for dark text.
const Color paleBg = Color(0xFFF5F7F6);

final TextTheme appTextTheme = TextTheme(
  // Mapping 'royalNavy' (#063d6c) to the main bold text
  displayLarge: TextStyle(color: royalNavy, fontWeight: FontWeight.bold, fontSize: 22),
  displayMedium: TextStyle(color: royalNavy, fontWeight: FontWeight.bold, fontSize: 18),
  displaySmall: TextStyle(color: royalNavy, fontWeight: FontWeight.bold, fontSize: 16),
  headlineMedium: TextStyle(color: royalNavy, fontWeight: FontWeight.bold, fontSize: 14),
  titleLarge: TextStyle(color: royalNavy, fontWeight: FontWeight.bold, fontSize: 16),
  titleMedium: TextStyle(color: royalNavy, fontWeight: FontWeight.w600, fontSize: 14),
  bodyLarge: TextStyle(color: royalNavy, fontSize: 14),
  bodyMedium: TextStyle(color: royalNavy, fontSize: 13),
  // Mapping 'deepTeal' (#095866) to the smaller/lighter text
  bodySmall: TextStyle(color: deepTeal, fontSize: 12),
);

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    // Using jungleGreen as Primary, pineGreen as Secondary, antiqueGold as Tertiary
    colorScheme: ColorScheme.fromSeed(
      seedColor: jungleGreen,
      primary: jungleGreen,
      secondary: pineGreen,
      tertiary: antiqueGold,
    ),
    scaffoldBackgroundColor: paleBg, // Kept light for readability
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: const IconThemeData(color: royalNavy),
      titleTextStyle: appTextTheme.displayLarge,
      centerTitle: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: antiqueGold, // Using Gold for the action button to make it pop
      foregroundColor: royalNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    textTheme: appTextTheme,
  );
}