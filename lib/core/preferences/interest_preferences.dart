import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InterestPreferences {
  static const interestsKey = 'selected_interests';
  static const onboardingCompletedKey = 'interests_onboarding_completed';
  static final changes = ValueNotifier<List<String>>(const []);

  const InterestPreferences._();

  static Future<List<String>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(interestsKey) ?? const [];
  }

  static Future<bool> hasCompletedOnboarding() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(onboardingCompletedKey) == true;
  }

  static Future<void> save(Iterable<String> interests) async {
    final updatedInterests = interests.toSet().toList();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(interestsKey, updatedInterests);
    await preferences.setBool(onboardingCompletedKey, true);
    changes.value = updatedInterests;
  }
}
