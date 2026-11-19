import 'dart:async';
import 'dart:math' as math;

import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_collapsing_header.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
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
        final header = HomeCollapsingHeader(topInset: insets.top);
        return stateObserver(
          builder: (context, state) {
            final recommended = state.workouts
                .where((workout) => DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            final others = state.workouts
                .where((workout) => !DateUtils.isSameDay(workout.scheduledDate, state.selectedDate))
                .toList(growable: false);
            return RefreshIndicator(
              onRefresh: viewModel.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: header,
                  ),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Программа с упражнениями и планом тренировок. Занимайтесь каждую неделю, чтобы двигаться к своей цели.',
                            style: theme.text.s14.w400.secondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _sectionTitle('Календарь'),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 62,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (context, index) {
                              final start = state.calendarStart;
                              final date = DateTime(start.year, start.month, start.day + index);
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: CalendarDayItem(
                                  weekday: _weekday(date),
                                  day: '${date.day}',
                                  isSelected: date == state.selectedDate,
                                  isToday: DateUtils.isSameDay(date, DateTime.now()),
                                  onTap: () => viewModel.selectDate(date),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _sectionTitle('Выберите тренировку'),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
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
                            Text('Не удалось загрузить тренировки', style: theme.text.s14.w400.secondary),
                            TextButton(onPressed: viewModel.load, child: const Text('Повторить')),
                          ],
                        ),
                      ),
                    )
                  else if (state.workouts.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverToBoxAdapter(
                        child: Text('Нет доступных тренировок', style: theme.text.s14.w400.secondary),
                      ),
                    )
                  else ...[
                    if (recommended.isNotEmpty) ...[
                      _workoutSectionLabel('РЕКОМЕНДУЕМ'),
                      _workoutList(recommended),
                      if (others.isNotEmpty) const SliverToBoxAdapter(child: SizedBox(height: 12)),
                    ],
                    if (others.isNotEmpty) ...[
                      _workoutSectionLabel('ВСЕ ТРЕНИРОВКИ'),
                      _workoutList(others),
                    ],
                  ],
                  SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 24)),
                  SliverLayoutBuilder(
                    builder: (context, constraints) => SliverToBoxAdapter(
                      child: SizedBox(
                        height: math.max(
                          0,
                          constraints.viewportMainAxisExtent +
                              header.maxExtent -
                              header.minExtent -
                              constraints.precedingScrollExtent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: UiKitTheme.of(context).text.s20.w700.primary,
  );

  Widget _workoutSectionLabel(String label) => SliverPadding(
    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
    sliver: SliverToBoxAdapter(child: Text(label, style: UiKitTheme.of(context).text.s10.w400.secondary)),
  );

  Widget _workoutList(List<WorkoutSummary> workouts) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverList.builder(
      itemCount: workouts.length,
      itemBuilder: (context, index) => Padding(
        key: ValueKey(workouts[index].id),
        padding: const EdgeInsets.only(bottom: 12),
        child: _workoutCard(workouts[index]),
      ),
    ),
  );

  Widget _workoutCard(WorkoutSummary workout) {
    final exercises = workout.exercises;
    final remaining = exercises.length - 4;
    return UiKitSummaryCard(
      title: workout.title,
      subtitle: workout.scheduledDate == null ? 'Без даты' : _weekday(workout.scheduledDate!),
      chips: ['${exercises.length} ${_exerciseLabel(exercises.length)}'],
      images: workoutMuscleImages(workout),
      items: exercises.take(4).map((exercise) => exercise.name).toList(growable: false),
      footer: remaining > 0 ? 'Ещё $remaining' : (exercises.isEmpty ? 'Упражнений пока нет' : null),
      onTap: () => _openWorkout(workout),
    );
  }

  void _openWorkout(WorkoutSummary workout) {
    if (workout.status == 'finished') {
      viewModel.openCompletedWorkout(workout.id);
    } else {
      viewModel.openWorkout(workout.id);
    }
  }

  String _exerciseLabel(int count) {
    final lastTwo = count % 100;
    if (lastTwo >= 11 && lastTwo <= 14) return 'упражнений';
    return switch (count % 10) {
      1 => 'упражнение',
      2 || 3 || 4 => 'упражнения',
      _ => 'упражнений',
    };
  }

  String _weekday(DateTime date) => const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'][date.weekday - 1];
}
