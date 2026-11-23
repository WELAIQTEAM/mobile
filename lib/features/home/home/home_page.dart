import 'dart:async';

import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_screen_layout.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';
import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget with HasInitialParams {
  const HomePage({super.key, required this.initialParams});

  @override
  final HomeInitialParams initialParams;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver, ViewModelStateMixinAuto<HomeViewState, HomeViewModel, HomePage> {
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(tomorrow.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _scheduleMidnightRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      backgroundColor: theme.background,
      bodyBuilder: (context, insets) {
        return stateObserver(
          builder: (context, state) {
            final recommended = state.workouts
                .where((workout) => DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            final others = state.workouts
                .where((workout) => !DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            return HomeScreenLayout(
              insets: insets,
              onRefresh: viewModel.load,
              calendar: HomeWeekCalendar(
                start: state.calendarStart,
                selected: state.selectedDate,
                today: DateTime.now(),
                hasWorkout: (date) => state.workouts.any((item) => DateUtils.isSameDay(item.scheduledDate, date)),
                onSelected: viewModel.selectDate,
              ),
              workouts: [
                if (state.isLoading)
                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [UiKitSummaryCardShimmer(), SizedBox(height: 12), UiKitSummaryCardShimmer()],
                      ),
                    ),
                  )
                else if (state.canRetryLoad)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Could not load workouts', style: theme.text.s14.w400.secondary),
                          TextButton(onPressed: viewModel.load, child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                else if (state.workouts.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Text('No workouts available', style: theme.text.s14.w400.secondary),
                    ),
                  )
                else
                  HomeWorkoutSections(
                    featuredCount: recommended.length,
                    availableCount: others.length,
                    featuredBuilder: (_, index) => _featuredWorkoutCard(recommended[index]),
                    availableBuilder: (_, index) => _workoutCard(others[index]),
                    onAllWorkouts: viewModel.showAllWorkouts,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _workoutCard(WorkoutSummary workout) {
    final date = workout.scheduledDate;
    final duration = workout.duration;
    return UiKitWorkoutCard(
      day: date == null ? 'Unscheduled' : _weekday(date),
      title: workout.title,
      summary: [
        if (duration != null && duration.inMinutes > 0) '${duration.inMinutes} min',
        '${workout.exercises.length} ${_exerciseLabel(workout.exercises.length)}',
      ].join(' · '),
      onTap: () => _openWorkout(workout),
    );
  }

  Widget _featuredWorkoutCard(WorkoutSummary workout) {
    final weekday = workout.scheduledDate == null ? 'UNSCHEDULED' : _weekday(workout.scheduledDate!).toUpperCase();
    return HomeFeaturedWorkoutCard(
      tag: '$weekday · RECOMMENDED',
      title: workout.title.toUpperCase(),
      summary: [
        if ((workout.duration?.inMinutes ?? 0) > 0) '${workout.duration!.inMinutes} min',
        '${workout.exercises.length} ${_exerciseLabel(workout.exercises.length)}',
      ].join(' · '),
      exercises: [
        for (final exercise in workout.exercises) (name: exercise.name, detail: null),
      ],
      actionLabel: workout.status == 'finished' ? 'VIEW WORKOUT' : 'START WORKOUT',
      onPressed: () => _openWorkout(workout),
    );
  }

  void _openWorkout(WorkoutSummary workout) {
    if (workout.status == 'finished') {
      viewModel.openCompletedWorkout(workout.id);
    } else {
      viewModel.openWorkout(workout.id);
    }
  }

  String _exerciseLabel(int count) => count == 1 ? 'exercise' : 'exercises';

  String _weekday(DateTime date) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
}
