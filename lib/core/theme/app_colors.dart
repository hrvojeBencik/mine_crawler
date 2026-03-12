import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Background
  static const Color background = Color(0xFF0A0E21);
  static const Color backgroundLight = Color(0xFF1A1A2E);
  static const Color surface = Color(0xFF16213E);
  static const Color surfaceLight = Color(0xFF1F2F50);

  // Primary (green — from Figma design system)
  static const Color primary = Color(0xFF4CAF50);
  static const Color primaryLight = Color(0xFF81C784);
  static const Color primaryDark = Color(0xFF388E3C);

  // Secondary
  static const Color secondary = Color(0xFFFFD700);
  static const Color secondaryLight = Color(0xFFFFE44D);

  // Semantic
  static const Color success = Color(0xFF00E676);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFAB40);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8D8D8D);
  static const Color textTertiary = Color(0xFF5A5A6A);

  // Borders & Dividers
  static const Color cardBorder = Color(0xFF2A2A4A);
  static const Color divider = Color(0xFF2A2A4A);

  // Biome zone colors (from game spec)
  static const Color grasslands = Color(0xFF4CAF50);
  static const Color dustlands = Color(0xFFFF9800);
  static const Color crystalCaves = Color(0xFF7C4DFF);
  static const Color magmaFields = Color(0xFFF44336);
  static const Color theAbyss = Color(0xFF263238);
  static const Color deepAbyss = Color(0xFF1A1A2E);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, backgroundLight],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary],
  );

  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, Color(0xFFFFA000)],
  );
}
