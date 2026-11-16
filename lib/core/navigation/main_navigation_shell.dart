import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';

class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: navigationShell,
    bottomNavigationBar: UiKitBottomNavigation(
      selectedIndex: navigationShell.currentIndex == 2 ? 3 : navigationShell.currentIndex,
      onSelected: (index) => navigationShell.goBranch(index == 3 ? 2 : index),
      destinations: const [
        UiKitNavigationDestination(label: 'Тренировки', icon: UiKitNavigationIcon.workouts),
        UiKitNavigationDestination(label: 'Журнал', icon: UiKitNavigationIcon.journal),
        UiKitNavigationDestination(label: 'Прогресс', icon: UiKitNavigationIcon.progress, enabled: false),
        UiKitNavigationDestination(label: 'Профиль', icon: UiKitNavigationIcon.profile),
      ],
    ),
  );
}
