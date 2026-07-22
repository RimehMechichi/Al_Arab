import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InterestPreferences {
  static const interestsKey = 'selected_interests';
  static const onboardingCompletedKey = 'interests_onboarding_completed';
  static final changes = ValueNotifier<List<String>>(const []);

  const InterestPreferences._();

  static String _keyFor(String baseKey, String? userId) {
    if (userId == null || userId.isEmpty) return baseKey;
    return '${baseKey}_$userId';
  }

  static Future<List<String>> load({String? userId}) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_keyFor(interestsKey, userId)) ?? const [];
  }

  static Future<bool> hasCompletedOnboarding({String? userId}) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_keyFor(onboardingCompletedKey, userId)) == true;
  }

  static Future<void> save(Iterable<String> interests, {String? userId}) async {
    final updatedInterests = interests.toSet().toList();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _keyFor(interestsKey, userId),
      updatedInterests,
    );
    await preferences.setBool(_keyFor(onboardingCompletedKey, userId), true);
    changes.value = updatedInterests;
  }
}
