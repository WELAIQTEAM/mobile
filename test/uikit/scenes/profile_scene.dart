import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/features/profile/profile/profile_layout.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';

const profileSize = Size(393, 1299);
Widget profileScene(ImageProvider portrait) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: 44)),
    child: Stack(
      fit: StackFit.expand,
      children: [
        ProfileLayout(
          name: 'Mark Peterson',
          photo: portrait,
          subtitle: 'Member since Oct 2026 · London',
          stats: (workouts: 21, streak: 3, records: 9, hours: 42),
          coach: 'Connected to ChatGPT',
          coachUpdate: 'Last update · 2 days ago',
          program: 'Full body strength',
          programDetail: 'Week 1 of 12 · 3× per week · Gym',
          week: 1,
          weeks: 12,
          agents: '1 connected',
          health: 'Connected',
          reminders: 'Mon Wed Fri',
          membership: 'Pro · yearly',
          onRefresh: () async {},
          onSignOut: () {},
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: UiKitBottomNavigation(
            destinations: MainNavigationShell.destinations,
            selectedIndex: 3,
            onSelected: (_) {},
          ),
        ),
      ],
    ),
  ),
);
