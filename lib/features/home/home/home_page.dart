import 'dart:async';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/features/home/home/home_live_workout_banner.dart';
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
    viewModel.visible = _homeVisible;
    router.routerDelegate.addListener(_routeChanged);
  }

  void _routeChanged() {
    final visible = _router?.state.name == HomeRoute.name;
    final returning = visible && !_homeVisible;
    _homeVisible = visible;
    viewModel.visible = visible;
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
    return UiKitScaffold(
      bodyBuilder: (context, insets) {
        return stateObserver(
          builder: (context, state) {
            final selected = state.selectedDate;
            final today = DateUtils.dateOnly(viewModel.today);
            final isToday = DateUtils.isSameDay(selected, today);
            final dateLabel = _dateLabel(selected);
            return HomeScreenLayout(
              program: state.program,
              finishedThisWeek: state.finishedThisWeek,
              openPrograms: state.openPrograms,
              onSelectProgram: viewModel.selectProgram,
              programsLoaded: state.programsLoaded,
              onAddProgram: viewModel.addProgram,
              insets: insets,
              liveBanner: switch (state.liveWorkout) {
                final session? => HomeLiveWorkoutBanner(
                  session: session,
                  insets: insets,
                  onResume: () => viewModel.resumeWorkout(session.workout),
                ),
                null => null,
              },
              onRefresh: viewModel.load,
              calendar: HomeWeekCalendar(
                start: state.calendarStart,
                selected: state.selectedDate,
                today: today,
                markersForDay: state.markersForDay,
                onSeeMonth: viewModel.seeMonth,
                onSelected: viewModel.selectDate,
              ),
              workouts: [
                if (state.canRetryLoad)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Could not load workouts', style: UiKitTheme.of(context).type.caption.secondary),
                          TextButton(onPressed: viewModel.load, child: const Text('Retry')),
                        ],
                      ),
                    ),
                  ),
                if (state.showEmptyDay || state.recommendedWorkouts.isNotEmpty || state.otherWorkouts.isNotEmpty)
                  HomeWorkoutSections(
                    dayTitle: isToday ? 'TODAY' : dateLabel,
                    emptyDay: state.showEmptyDay ? HomeEmptyWorkoutCard(day: selected, today: today) : null,
                    featuredCount: state.recommendedWorkouts.length,
                    availableCount: state.otherWorkouts.length,
                    onAllWorkouts: isToday && state.recommendedWorkouts.any((w) => w.status == 'finished')
                        ? viewModel.seeMonth
                        : null,
                    featuredBuilder: (_, index) => _featuredWorkoutCard(
                      state.recommendedWorkouts[index],
                      state.liveWorkout,
                      isToday ? 'Done today' : 'Done · $dateLabel',
                      state.completedStats[state.recommendedWorkouts[index].id],
                      state.featuredExercises[state.recommendedWorkouts[index].id],
                    ),
                    availableBuilder: (_, index) => _workoutCard(state.otherWorkouts[index]),
                  ),
                if (state.availableFailed)
                  SliverToBoxAdapter(
                    child: TextButton(
                      onPressed: () => viewModel.loadMoreAvailable(retry: true),
                      child: const Text('Could not load available workouts · Retry'),
                    ),
                  )
                else if (state.canLoadAvailable)
                  SliverLayoutBuilder(
                    builder: (_, constraints) {
                      if (constraints.remainingCacheExtent > 0) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && _homeVisible && viewModel.state.canLoadAvailable) {
                            unawaited(viewModel.loadMoreAvailable());
                          }
                        });
                      }
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    },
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
      muscles: viewModel.state.workoutMuscles[workout.id] ?? const [],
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
    HomeLiveWorkout? session,
    String completedLabel,
    HomeCompletedStats? stats,
    List<HomeFeaturedExercise>? loadedExercises,
  ) {
    if (workout.status == 'finished') {
      final bests = stats?.personalBests ?? 0;
      return UiKitWorkoutCard.completed(
        day: completedLabel,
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
    final live = session?.workout.id == workout.id ? session : null;
    final exercises = loadedExercises ?? const <HomeFeaturedExercise>[];
    return HomeFeaturedWorkoutCard(
      live: live,
      muscles: viewModel.state.workoutMuscles[workout.id] ?? const [],
      tag: '$weekday · RECOMMENDED',
      title: workout.title.toUpperCase(),
      summary: [
        if ((workout.duration?.inMinutes ?? 0) > 0) '${workout.duration!.inMinutes} min',
        '${exercises.length} ${_exerciseLabel(exercises.length)}',
      ].join(' · '),
      exercises: exercises,
      actionLabel: live == null ? 'REVIEW WORKOUT' : 'RESUME WORKOUT',
      onPressed: live == null ? () => _openWorkout(workout) : () => viewModel.resumeWorkout(live.workout),
    );
  }

  void _openWorkout(WorkoutSummary workout) {
    if (workout.status == 'finished') {
      viewModel.openCompletedWorkout(workout.id);
    } else if (workout is Workout) {
      viewModel.openWorkout(workout);
    }
  }

  String _exerciseLabel(int count) => count == 1 ? 'exercise' : 'exercises';

  String _scheduledDay(DateTime date) {
    final today = viewModel.today;
    final startOfNextWeek = DateTime(today.year, today.month, today.day + 8 - today.weekday);
    final followingWeek = DateTime(today.year, today.month, today.day + 15 - today.weekday);
    return !date.isBefore(startOfNextWeek) && date.isBefore(followingWeek) ? 'Next ${_weekday(date)}' : _weekday(date);
  }

  String _dateLabel(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${_weekday(date)}, ${months[date.month - 1]} ${date.day}';
  }

  String _weekday(DateTime date) => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
}
