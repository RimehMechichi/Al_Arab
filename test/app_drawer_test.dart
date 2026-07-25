import 'package:alarab/core/router/app_routes.dart';
import 'package:alarab/shared/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('drawer exposes native information destinations', (tester) async {
    String? selectedRoute;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: AppSideDrawer(
            onHomeSelected: () {},
            onSectionSelected: (_) {},
            onRouteSelected: (route) => selectedRoute = route,
          ),
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('سياسة الخصوصية'),
      300,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('اتصل بنا'), findsOneWidget);
    expect(find.text('عن صحيفة العرب'), findsOneWidget);
    expect(find.text('سياسة الخصوصية'), findsOneWidget);

    await tester.tap(find.text('اتصل بنا'));
    await tester.pumpAndSettle();

    expect(selectedRoute, AppRoutes.contact);
  });
}
