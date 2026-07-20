import 'package:flutter/material.dart';
import 'app_text_styles.dart';
import 'app_colors.dart';

class AppText {
  const AppText._();

  static TextStyle brandWord({Color? color}) =>
      AppTextStyles.textTheme.displaySmall!.copyWith(
        color: color ?? AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      );

  static TextStyle slideTitle({Color? color}) => AppTextStyles
      .textTheme
      .displayMedium!
      .copyWith(color: color ?? AppColors.textPrimary, height: 1.05);

  static TextStyle slideDesc() => AppTextStyles.textTheme.bodyMedium!.copyWith(
    color: AppColors.textSecondary,
  );

  static TextStyle eyebrow() => AppTextStyles.textTheme.labelLarge!.copyWith(
    color: AppColors.primary,
    fontWeight: FontWeight.w700,
  );

  static TextStyle button() => const TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static TextStyle ghostButton() => AppTextStyles.textTheme.labelMedium!
      .copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600);

  static TextStyle tagline() =>
      AppTextStyles.textTheme.titleMedium!.copyWith(color: Colors.white);
}
