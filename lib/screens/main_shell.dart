import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/bottom_nav.dart';
import 'voice/voice_controller.dart';

/// Hosts the five main tabs inside a persistent bottom navigation bar.
/// Each tab keeps its own navigation state via [StatefulNavigationShell].
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const int _voiceBranch = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) {
          final current = navigationShell.currentIndex;
          // Leaving Voice mid-flow: stop the (simulated) recorder so its timer
          // and animation don't keep running off-screen. (Audit F4)
          if (current == _voiceBranch && index != _voiceBranch) {
            ref.read(voiceControllerProvider.notifier).reset();
          }
          navigationShell.goBranch(
            index,
            // Re-tapping the active tab returns it to its root.
            initialLocation: index == current,
          );
        },
      ),
    );
  }
}
