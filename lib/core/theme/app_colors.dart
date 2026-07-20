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

  // Text colors
  static const Color textPrimary = Color(0xFF1A1A1A); // Almost black
  static const Color textSecondary = Color(0xFF6B6B6B); // Medium grey
  static const Color textHint = Color(0xFFB0B0B0); // Light grey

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

  // Backwards-compatible aliases used across the UI
  static const Color white = Color(0xFFFFFFFF);
  static const Color red = primary;
  static const Color redDeep = primaryDark;
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldSoft = Color(0xFFEDCF9A);
  static const Color cream = Color(0xFFF7F2EA);
  static const Color paper = surface;
  static const Color dotInactive = Color(0xFFE0E0E0);
}
