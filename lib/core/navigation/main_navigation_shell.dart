import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const destinations = [
    UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
    UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
    UiKitNavigationDestination(label: 'AI agents', icon: UiKitNavigationIcon.aiAgents, enabled: false),
    UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
  ];

  // Branch 1 (Journal) is still reachable from workout flows.
  static const _branchForTab = <int?>[0, 2, null, 3];

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: navigationShell,
    bottomNavigationBar: UiKitBottomNavigation(
      selectedIndex: _branchForTab.indexOf(navigationShell.currentIndex),
      onSelected: (index) {
        final branch = _branchForTab[index];
        if (branch != null) navigationShell.goBranch(branch);
      },
      destinations: destinations,
    ),
  );
}
