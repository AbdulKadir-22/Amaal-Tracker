import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'app_bottom_nav_bar.dart';

/// Main shell scaffold wrapping the [StatefulNavigationShell].
///
/// Controls conditional rendering of the [AppBottomNavBar] via [showBottomNav].
/// Uses `extendBody: true` so content renders full height behind the floating nav bar.
class MainShellScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final bool showBottomNav;

  const MainShellScaffold({
    super.key,
    required this.navigationShell,
    this.showBottomNav = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: showBottomNav
          ? AppBottomNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
            )
          : null,
    );
  }
}
