// lib/core/theme/app_spacing.dart
import 'package:flutter/material.dart';

class AppSpacing {
  // Base spacing unit (4px)
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Specific dimensions
  static const double cardPadding = 16.0;
  static const double screenPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonHeight = 48.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 64.0;

  // Gaps
  static const Widget gapXs = SizedBox(width: xs, height: xs);
  static const Widget gapSm = SizedBox(width: sm, height: sm);
  static const Widget gapMd = SizedBox(width: md, height: md);
  static const Widget gapLg = SizedBox(width: lg, height: lg);
  static const Widget gapXl = SizedBox(width: xl, height: xl);
  static const Widget gapXxl = SizedBox(width: xxl, height: xxl);

  // Horizontal gaps
  static const Widget horizontalGapXs = SizedBox(width: xs);
  static const Widget horizontalGapSm = SizedBox(width: sm);
  static const Widget horizontalGapMd = SizedBox(width: md);
  static const Widget horizontalGapLg = SizedBox(width: lg);
  static const Widget horizontalGapXl = SizedBox(width: xl);

  // Vertical gaps
  static const Widget verticalGapXs = SizedBox(height: xs);
  static const Widget verticalGapSm = SizedBox(height: sm);
  static const Widget verticalGapMd = SizedBox(height: md);
  static const Widget verticalGapLg = SizedBox(height: lg);
  static const Widget verticalGapXl = SizedBox(height: xl);
}
