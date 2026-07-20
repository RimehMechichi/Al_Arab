import 'package:alarab/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('text buttons animate between disabled and enabled states', (
    tester,
  ) async {
    var enabled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: enabled ? () {} : null,
                  child: const Text('Continue'),
                ),
                ElevatedButton(
                  onPressed: () => setState(() => enabled = true),
                  child: const Text('Enable'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Enable'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}
