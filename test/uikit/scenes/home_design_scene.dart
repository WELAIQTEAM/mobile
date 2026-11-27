import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_screen_layout.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

/// The design frame after removing the Program section and its trailing gap.
const homeDesignSize = Size(393, 1852);

class HomeDesignScene extends StatelessWidget {
  const HomeDesignScene({super.key});

  static const workouts = [
    ('Thu', 'Upper body push', '45 min · 7 exercises'),
    ('Sat', 'Full body power', '55 min · 9 exercises'),
    ('Next Tue', 'Legs & glutes', '50 min · 8 exercises'),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: UiKitTheme.of(context).colors.bgMain,
    child: Stack(
      fit: StackFit.expand,
      children: [
        HomeScreenLayout(
          insets: const EdgeInsets.only(bottom: 87),
          onRefresh: () async {},
          calendar: HomeWeekCalendar(
            start: DateTime(2025, 6, 9),
            selected: DateTime(2025, 6, 10),
            today: DateTime(2025, 6, 10),
            hasWorkout: (day) => day.day == 9,
            onSelected: (_) {},
          ),
          workouts: [
            HomeWorkoutSections(
              featuredCount: 1,
              availableCount: workouts.length,
              onAllWorkouts: () {},
              featuredBuilder: (_, _) => HomeFeaturedWorkoutCard(
                tag: 'TUE · RECOMMENDED',
                title: 'LEGS & GLUTES',
                summary: '50 min · 8 exercises · Gym',
                exercises: const [
                  (name: 'Cat-cow', detail: 'Warm-up'),
                  (name: 'Romanian deadlift', detail: '4 × 8'),
                  (name: 'Hip thrust', detail: '4 × 10'),
                  (name: 'Bulgarian split squat', detail: '3 × 10 / leg'),
                  (name: 'Cable kickback', detail: '3 × 12'),
                  (name: 'Lying leg curl', detail: '3 × 12'),
                  (name: 'Abductor machine', detail: '3 × 15'),
                  (name: 'Standing calf raise', detail: '3 × 15'),
                ],
                actionLabel: 'REVIEW WORKOUT',
                onPressed: () {},
              ),
              availableBuilder: (_, index) {
                final (day, title, summary) = workouts[index];
                return UiKitWorkoutCard(day: day, title: title, summary: summary, onTap: () {});
              },
            ),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: UiKitBottomNavigation(
            selectedIndex: 0,
            onSelected: (_) {},
            destinations: const [
              UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
              UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
              UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
              UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
            ],
          ),
        ),
      ],
    ),
  );
}
