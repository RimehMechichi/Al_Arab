import 'package:alarab/core/preferences/interest_preferences.dart';
import 'package:alarab/features/onboarding/presentation/pages/interests_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('saves selected interests before continuing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(home: InterestsPage(onCompleted: () => completed = true)),
    );

    expect(find.text('متابعة إلى موجزي'), findsOneWidget);
    await tester.tap(find.text('اقتصاد'));
    await tester.scrollUntilVisible(
      find.text('رياضة'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('رياضة'));
    await tester.tap(find.text('متابعة إلى موجزي'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(await InterestPreferences.load(), ['اقتصاد', 'رياضة']);
    expect(await InterestPreferences.hasCompletedOnboarding(), isTrue);
  });
}
