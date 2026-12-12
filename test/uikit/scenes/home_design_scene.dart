import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/features/home/home/home_live_workout_banner.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_screen_layout.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

import 'package:fitai/features/home/domain/model/training_program.dart';

const homeDesignSize = Size(393, 2081);
const homeDoneDesignSize = Size(393, 1614);
const homeActiveDesignSize = Size(393, 2149);

class HomeDesignScene extends StatelessWidget {
  const HomeDesignScene({super.key, this.active = false, this.completed = false});
  final bool active, completed;
  static final session = HomeLiveWorkout(
    const Workout(
      templateId: 't',
      id: 'live',
      title: 'Legs & glutes',
      status: 'in_progress',
      plan: [
        PlannedExercise(
          id: 'p',
          exerciseId: 'cat',
          position: 0,
          sets: [PlannedSet(id: 's', position: 0, kind: 'warmup')],
        ),
      ],
    ),
    muscles: ['Glutes', 'Hamstrings', 'Quads'],
  );

  static const workouts = [
    ('Thu', 'Upper body push', '45 min · 7 exercises'),
    ('Sat', 'Full body power', '55 min · 9 exercises'),
    ('Next Tue', 'Legs & glutes', '50 min · 7 exercises'),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: UiKitTheme.of(context).colors.bgMain,
    child: Stack(
      fit: StackFit.expand,
      children: [
        HomeScreenLayout(
          programsLoaded: true,
          finishedThisWeek: completed ? 1 : 0,
          onAddProgram: () {},
          program: TrainingProgram(
            id: 'program',
            title: 'Full body strength',
            status: 'active',
            startDate: DateTime(2025, 6, 9),
            durationWeeks: 12,
            currentWeek: 1,
            currentPhase: 1,
            phases: const [
              (title: 'Adaptation', durationWeeks: 4),
              (title: 'Build', durationWeeks: 4),
              (title: 'Peak', durationWeeks: 4),
            ],
            weekdays: const [1, 3, 5],
            counts: (total: 36, finished: 1),
          ),
          insets: const EdgeInsets.only(top: 44, bottom: 87),
          liveBanner: active
              ? HomeLiveWorkoutBanner(session: session, insets: const EdgeInsets.only(top: 44), onResume: () {})
              : null,
          onRefresh: () async {},
          calendar: HomeWeekCalendar(
            start: DateTime(2025, 6, 9),
            selected: DateTime(2025, 6, 10),
            today: DateTime(2025, 6, 10),
            markersForDay: (day) => (
              planned: [if (!completed) 10, 12, 14].contains(day.day),
              done: day.day == 9 || (completed && day.day == 10),
            ),
            onSeeMonth: () {},
            onSelected: (_) {},
          ),
          workouts: [
            HomeWorkoutSections(
              featuredCount: 1,
              availableCount: workouts.length,
              onAllWorkouts: completed ? () {} : null,
              featuredBuilder: (_, _) => completed
                  ? UiKitWorkoutCard.completed(
                      day: 'Done today',
                      title: 'Legs & glutes',
                      summary: '52 min · 6,600 kg · 2 personal bests',
                      onTap: () {},
                    )
                  : HomeFeaturedWorkoutCard(
                      live: active ? session : null,
                      muscles: const ['Glutes', 'Hamstrings', 'Quads', 'hips'],
                      tag: 'TUE · RECOMMENDED',
                      title: 'LEGS & GLUTES',
                      summary: active ? '1 exercise' : '50 min · 7 exercises · Gym',
                      exercises: active
                          ? const [(name: 'Cat-cow', detail: 'Warm-up')]
                          : const [
                              (name: 'Cat-cow', detail: 'Warm-up'),
                              (name: 'Romanian deadlift', detail: '3 × 10'),
                              (name: 'Goblet squat', detail: '3 × 10'),
                              (name: 'Squat hold', detail: '3 × 15'),
                              (name: 'Cable kickback', detail: '3 × 10'),
                              (name: 'Abductor machine', detail: '3 × 10'),
                              (name: 'Stretching', detail: 'Cool down'),
                            ],
                      actionLabel: active ? 'RESUME WORKOUT' : 'REVIEW WORKOUT',
                      onPressed: () {},
                    ),
              availableBuilder: (_, index) {
                final (day, title, summary) = workouts[index];
                const muscles = [
                  ['Chest', 'Shoulders', 'Triceps'],
                  ['Legs', 'Back', 'Shoulders', 'core'],
                  ['Glutes', 'Hamstrings', 'Quads', 'hips'],
                ];
                return UiKitWorkoutCard(
                  muscles: muscles[index],
                  day: day,
                  title: title,
                  summary: summary,
                  onTap: () {},
                );
              },
            ),
          ],
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: UiKitBottomNavigation(
            selectedIndex: 0,
            onSelected: (_) {},
            destinations: MainNavigationShell.destinations,
          ),
        ),
      ],
    ),
  );
}
