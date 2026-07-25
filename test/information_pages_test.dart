import 'package:alarab/features/information/presentation/pages/about_page.dart';
import 'package:alarab/features/information/presentation/pages/contact_page.dart';
import 'package:alarab/features/information/presentation/pages/privacy_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('about page renders native content', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));

    expect(find.text('عن صحيفة العرب'), findsOneWidget);
    expect(find.text('صحافة عربية مستقلة'), findsOneWidget);
    expect(find.text('منذ 1977'), findsOneWidget);
  });

  testWidgets('privacy page renders privacy sections', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPage()));

    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('البيانات التي يستخدمها التطبيق'), findsOneWidget);
    expect(find.text('التحكم في بياناتك'), findsOneWidget);
  });

  testWidgets('contact page validates its native form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ContactPage()));

    await tester.tap(find.text('إرسال عبر تطبيقات الجهاز'));
    await tester.pump();

    expect(find.text('يرجى إدخال الاسم'), findsOneWidget);
    expect(find.text('يرجى كتابة رسالة لا تقل عن 10 أحرف'), findsOneWidget);
  });
}
