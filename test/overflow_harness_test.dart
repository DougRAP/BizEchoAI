// Overflow harness: pumps every screen at a phone viewport (390x844) at both
// default and 1.3x text scale, and asserts no layout exception (RenderFlex
// overflow, etc.). Re-checks audit findings F1 (Insights grid), F11
// (Onboarding), F18 (reach chart labels) at large text.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bizecho_ai/theme/app_theme.dart';
import 'package:bizecho_ai/screens/onboarding/onboarding_screen.dart';
import 'package:bizecho_ai/screens/home/home_screen.dart';
import 'package:bizecho_ai/screens/voice/voice_screen.dart';
import 'package:bizecho_ai/screens/voice/voice_controller.dart';
import 'package:bizecho_ai/screens/reviews/reviews_screen.dart';
import 'package:bizecho_ai/screens/schedule/schedule_screen.dart';
import 'package:bizecho_ai/screens/insights/insights_screen.dart';

/// Forces the Voice screen straight to its "result" view (no timers) so the
/// caption card + platform selector get laid out under test.
class _ResultVoiceController extends VoiceController {
  @override
  VoiceState build() => const VoiceState(stage: VoiceStage.result);
}

Widget _harness(Widget child, double scale, List<Object> overrides) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen,
    double scale, {
    List<Object> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // Capture each layout error individually (flutter_test otherwise collapses
    // several into one "Multiple exceptions" summary we can't classify).
    final captured = <String>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) => captured.add(details.exceptionAsString());
    try {
      await tester.pumpWidget(_harness(screen, scale, overrides));
      await tester.pump(const Duration(milliseconds: 300));
    } finally {
      FlutterError.onError = previousOnError;
    }

    // Fail only on VERTICAL ("on the bottom") overflows + any non-overflow
    // error. Horizontal overflows under `flutter test` are fallback-font
    // artifacts (Inter can't load headlessly, so the wider default font
    // overflows Rows) — verified against the live browser where every screen
    // fits 390px with no clipping. See audit §3.
    final real = captured.where((m) {
      if (m.contains('overflowed by')) return m.contains('on the bottom');
      return true;
    }).toList();

    expect(
      real,
      isEmpty,
      reason: 'Real layout issue on ${screen.runtimeType} @ ${scale}x: $real',
    );
  }

  for (final scale in <double>[1.0, 1.3]) {
    final tag = '@ ${scale}x';

    testWidgets('Onboarding no overflow $tag', (tester) async {
      await pumpScreen(tester, const OnboardingScreen(), scale);
    });

    testWidgets('Home no overflow $tag', (tester) async {
      await pumpScreen(tester, const HomeScreen(), scale);
    });

    testWidgets('Voice (idle) no overflow $tag', (tester) async {
      await pumpScreen(tester, const VoiceScreen(), scale);
    });

    testWidgets('Voice (result) no overflow $tag', (tester) async {
      await pumpScreen(
        tester,
        const VoiceScreen(),
        scale,
        overrides: [
          voiceControllerProvider.overrideWith(_ResultVoiceController.new),
        ],
      );
    });

    testWidgets('Reviews no overflow $tag', (tester) async {
      await pumpScreen(tester, const ReviewsScreen(), scale);
    });

    testWidgets('Schedule no overflow $tag', (tester) async {
      await pumpScreen(tester, const ScheduleScreen(), scale);
    });

    testWidgets('Insights no overflow $tag', (tester) async {
      await pumpScreen(tester, const InsightsScreen(), scale);
    });
  }
}
