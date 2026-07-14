import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_theme.dart';

// Theme mode state
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.light;
  }

  void toggleTheme() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }

  void setLightTheme() {
    state = ThemeMode.light;
  }

  void setDarkTheme() {
    state = ThemeMode.dark;
  }

  void setSystemTheme() {
    state = ThemeMode.system;
  }
}

final themeNotifierProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

// For easier access to theme data
final appThemeProvider = Provider<ThemeData>((ref) {
  final themeMode = ref.watch(themeNotifierProvider);

  // For now only light theme, extend with a darkTheme() in AppTheme later
  return AppTheme.lightTheme();
});