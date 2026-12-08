import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clinic_app/main.dart';

void main() {
  testWidgets('ClinicDemo renders with phone aspect ratio on laptop and responds to taps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: ClinicDemo()));
    await tester.pumpAndSettle();

    final aspectBox = tester.getSize(find.byType(LayoutBuilder));
    expect(aspectBox.width, lessThan(aspectBox.height));
    expect(aspectBox.height, closeTo(768, 1));

    // Page 0 -> tap to go to Page 1
    await tester.tap(find.bySemanticsLabel('الانتقال إلى البداية'));
    await tester.pumpAndSettle();

    // Page 1 -> tap skip to go to Page 2
    await tester.tap(find.bySemanticsLabel('تخطي'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('ClinicDemo responds to touch on phone viewport',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: ClinicDemo()));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('الانتقال إلى البداية'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('تخطي'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(2));
  });
}
