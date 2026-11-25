import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: navigationShell,
    bottomNavigationBar: UiKitBottomNavigation(
      selectedIndex: navigationShell.currentIndex,
      onSelected: navigationShell.goBranch,
      destinations: navigationShell.currentIndex != 3 ? const [
        UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
        UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
        UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
        UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
      ] : const [
        UiKitNavigationDestination(label: 'Тренировки', icon: UiKitNavigationIcon.workouts),
        UiKitNavigationDestination(label: 'Журнал', icon: UiKitNavigationIcon.journal),
        UiKitNavigationDestination(label: 'Прогресс', icon: UiKitNavigationIcon.progress),
        UiKitNavigationDestination(label: 'Профиль', icon: UiKitNavigationIcon.profile),
      ],
    ),
  );
}
