import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/bottom_nav.dart';

/// Hosts the five main tabs inside a persistent bottom navigation bar.
/// Each tab keeps its own navigation state via [StatefulNavigationShell].
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          // Re-tapping the active tab returns it to its root.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
