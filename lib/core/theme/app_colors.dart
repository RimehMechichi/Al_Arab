import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors
  static const Color primary = Color(0xFF9C1B20); // Bordeaux red
  static const Color primaryDark = Color(0xFF7A1519); // Darker variant
  static const Color primaryLight = Color(0xFFB8282D); // Lighter variant

  // Category badges
  static const Color accent = Color(0xFFC4161C); // Bright red for tags

  // Background & surfaces
  static const Color background = Color(0xFFECE7E7); // Light grey
  static const Color surface = Color(0xFFFFFFFF); // White for cards
  static const Color surfaceSecondary = Color(0xFFF2F2F7);

  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A); // Almost black
  static const Color textSecondary = Color(0xFF6B6B6B); // Medium grey
  static const Color textTertiary = Color(0xFF8E8E93);
  static const Color textHint = Color(0xFFB0B0B0); // Light grey

  // Dark theme colors
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceSecondary = Color(0xFF2C2C2E);
  static const Color darkTextPrimary = Color(0xFFF2F2F7);
  static const Color darkTextSecondary = Color(0xFFAEAEB2);
  static const Color darkTextTertiary = Color(0xFF8E8E93);

  // Semantic colors
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57F17);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  // Shadows
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 1)),
  ];

  // Aliases used by the onboarding and splash experiences.
  static const Color white = Color(0xFFFFFFFF);
  static const Color red = primary;
  static const Color redDeep = primaryDark;
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0xFFEDCF9A);
  static const Color cream = Color(0xFFF7F2EA);
  static const Color paper = surface;
  static const Color dotInactive = Color(0xFFE0E0E0);
}
