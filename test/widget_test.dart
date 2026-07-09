// Smoke test: the app boots to the onboarding screen without throwing.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bizecho_ai/main.dart';

void main() {
  testWidgets('App boots to onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BizEchoApp()));
    await tester.pump();

    // The onboarding "Continue" call-to-action should be present on launch.
    expect(find.text('Continue'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
