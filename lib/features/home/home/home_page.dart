import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';

import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_screen_layout.dart';
import 'package:fitai/features/home/home/home_week_calendar.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';
import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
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
  GoRouter? _router;
  bool _homeVisible = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (router == _router) return;
    _router?.routerDelegate.removeListener(_routeChanged);
    _router = router;
    _homeVisible = router.state.name == HomeRoute.name;
    router.routerDelegate.addListener(_routeChanged);
  }

  void _routeChanged() {
    final visible = _router?.state.name == HomeRoute.name;
    final returning = visible && !_homeVisible;
    _homeVisible = visible;
    if (returning) unawaited(viewModel.load());
  }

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
      if (_homeVisible) unawaited(viewModel.load());
      setState(() {});
      _scheduleMidnightRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_homeVisible) unawaited(viewModel.load());
      setState(() {});
      _scheduleMidnightRefresh();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _router?.routerDelegate.removeListener(_routeChanged);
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
            return HomeScreenLayout(
              insets: insets,
              onRefresh: viewModel.load,
              calendar: HomeWeekCalendar(
                start: state.calendarStart,
                selected: state.selectedDate,
                today: viewModel.today,
                hasWorkout: state.hasWorkoutOn,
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
                  ),
                if (state.canRetryLoad)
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
                  ),
                if (!state.isLoading &&
                    !state.canRetryLoad &&
                    state.recommendedWorkouts.isEmpty &&
                    state.otherWorkouts.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Text('No workouts available', style: theme.text.s14.w400.secondary),
                    ),
                  ),
                if (state.recommendedWorkouts.isNotEmpty || state.otherWorkouts.isNotEmpty)
                  HomeWorkoutSections(
                    featuredCount: state.recommendedWorkouts.length,
                    availableCount: state.otherWorkouts.length,
                    featuredBuilder: (_, index) => _featuredWorkoutCard(
                      state.recommendedWorkouts[index],
                      state.completedStats[state.recommendedWorkouts[index].id],
                      state.featuredExercises[state.recommendedWorkouts[index].id],
                    ),
                    availableBuilder: (_, index) => _workoutCard(state.otherWorkouts[index]),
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
      day: date == null ? 'Unscheduled' : _scheduledDay(date),
      title: workout.title,
      summary: [
        if (duration != null && duration.inMinutes > 0) '${duration.inMinutes} min',
        '${workout.exercises.length} ${_exerciseLabel(workout.exercises.length)}',
      ].join(' · '),
      onTap: () => _openWorkout(workout),
    );
  }

  Widget _featuredWorkoutCard(
    WorkoutSummary workout,
    HomeCompletedStats? stats,
    List<HomeFeaturedExercise>? loadedExercises,
  ) {
    if (workout.status == 'finished') {
      final bests = stats?.personalBests ?? 0;
      return UiKitWorkoutCard.completed(
        day: DateUtils.isSameDay(homeWorkoutDate(workout), viewModel.today) ? 'Done today' : 'Completed',
        title: workout.title,
        summary: [
          if (workout.duration case final duration?) '${duration.inMinutes} min',
          if (stats != null && stats.volume > 0) '${journalMetricNumber(stats.volume)} kg',
          if (bests > 0) '$bests personal best${bests == 1 ? '' : 's'}',
        ].join(' · '),
        onTap: () => viewModel.openCompletedWorkout(workout.id),
      );
    }
    final weekday = workout.scheduledDate == null ? 'UNSCHEDULED' : _weekday(workout.scheduledDate!).toUpperCase();
    final exercises = loadedExercises ?? homeFeaturedExercises(workout, workout is Workout ? workout : null);
    return HomeFeaturedWorkoutCard(
      tag: '$weekday · RECOMMENDED',
      title: workout.title.toUpperCase(),
      summary: [
        if ((workout.duration?.inMinutes ?? 0) > 0) '${workout.duration!.inMinutes} min',
        '${exercises.length} ${_exerciseLabel(exercises.length)}',
      ].join(' · '),
      exercises: exercises,
      actionLabel: 'REVIEW WORKOUT',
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

  String _scheduledDay(DateTime date) {
    final today = viewModel.today;
    final startOfNextWeek = DateTime(today.year, today.month, today.day + 8 - today.weekday);
    final followingWeek = DateTime(today.year, today.month, today.day + 15 - today.weekday);
    return !date.isBefore(startOfNextWeek) && date.isBefore(followingWeek) ? 'Next ${_weekday(date)}' : _weekday(date);
  }

  String _weekday(DateTime date) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
}
