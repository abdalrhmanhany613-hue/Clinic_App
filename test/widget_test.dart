import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clinic_app/main.dart';

void main() {
  testWidgets('ClinicApp renders cleanly on laptop and navigates to login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ClinicApp());
    await tester.pumpAndSettle();

    expect(find.text('العيادة الذكية'), findsOneWidget);

    await tester.tap(find.text('العيادة الذكية'));
    await tester.pumpAndSettle();

    expect(find.text('مرحبًا بك في عيادتي'), findsOneWidget);

    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsNWidgets(2));
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('ClinicApp responds to touch on phone viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ClinicApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('العيادة الذكية'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
  });
}
