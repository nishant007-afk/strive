// Smoke test for core branding widgets that render without Hive/network.
//
// The full StriveApp needs Hive boxes and platform services, so it is
// covered by integration/manual runs rather than this widget test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strive/widgets/strive_logo.dart';

void main() {
  testWidgets('StriveLogo renders at the requested size',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: StriveLogo(size: 120, showGlow: false),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(StriveLogo), findsOneWidget);
    expect(tester.getSize(find.byType(StriveLogo)), const Size(120, 120));
  });
}
