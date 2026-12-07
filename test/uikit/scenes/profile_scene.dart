import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/features/profile/profile/profile_layout.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';

const profileSize = Size(393, 1161);
const profileMultipleSize = Size(393, 1238);
Widget profileScene(ImageProvider portrait, {bool multiple = false}) => Builder(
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
          programs: [
            TrainingProgram(
              id: 'strength',
              title: 'Full body strength',
              status: 'active',
              startDate: DateTime(2026),
              durationWeeks: 12,
              currentWeek: 3,
              phases: const [],
              counts: (total: 36, finished: 6, skipped: 0),
            ),
            if (multiple)
              TrainingProgram(
                id: 'run',
                title: '5k run plan',
                status: 'scheduled',
                startDate: DateTime(2027),
                durationWeeks: 4,
                phases: const [],
                counts: (total: 12, finished: 0, skipped: 0),
              ),
          ],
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
