import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFFF3F5FA);
  static const card = Colors.white;
  static const primary = Color(0xFF6C4CE7); // Purple
  static const primaryDark = Color(0xFF5A3FCE);
  static const accent = Color(0xFF8A63F4);
  static const textDark = Color(0xFF1E1E1E);
  static const textLight = Color(0xFF1E1E1E);
  static const textLight2 = Color(0xFF6B7100);
  static const border = Color(0xFFE7E8EE);
  static const success = Color(0xFF1B8F46);
  static const successBg = Color(0xFFEFFAF1);
  static const todoBg = Color(0xFFF0ECFF);
}

ThemeData buildAppTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    cardColor: Colors.blueGrey,
    shadowColor: const Color(0x14000000),
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).copyWith(
      titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 22),
      bodyMedium: GoogleFonts.poppins(fontSize: 14),
    ),
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.card,
      onSurface: AppColors.textDark,
      onPrimary: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      scrolledUnderElevation: 0,
    ),
    cardTheme: const CardTheme(surfaceTintColor: Colors.white, color: Colors.white),
    dialogTheme: const DialogTheme(surfaceTintColor: Colors.white),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      indicatorColor: Color(0xFFEDEBFE),
      height: 68,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: AppColors.textLight),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.3),
      ),
    ),
  );
}