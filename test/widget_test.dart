import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hookcast/main.dart';

void main() {
  testWidgets('HookCast boots and shows the app shell', (WidgetTester tester) async {
    await tester.pumpWidget(const HookCastApp());
    // One frame only — the forecast loads async; we just confirm it builds.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
