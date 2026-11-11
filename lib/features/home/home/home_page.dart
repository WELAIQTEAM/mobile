import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/core/presentation/fit_shimmer.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card.dart';
import 'package:fitai/uikit/components/text/ui_kit_title_subtitle.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget with HasInitialParams {
  const HomePage({super.key, required this.initialParams});

  @override
  final HomeInitialParams initialParams;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with ViewModelStateMixinAuto<HomeViewState, HomeViewModel, HomePage> {
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF040B0E),
      body: SafeArea(
        child: stateObserver(
          builder: (context, state) => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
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
                          onTap: () => viewModel.selectDate(date),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _sectionTitle('Тренировки'),
                ),
                const SizedBox(height: 12),
                if (state.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FitShimmer(
                      child: Column(
                        children: [
                          _workoutSkeleton(),
                          const SizedBox(height: 12),
                          _workoutSkeleton(),
                        ],
                      ),
                    ),
                  )
                else if (state.canRetryLoad)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Не удалось загрузить тренировки', style: theme.text.s14.w400.secondary),
                        TextButton(onPressed: viewModel.load, child: const Text('Повторить')),
                      ],
                    ),
                  )
                else if (state.selectedWorkouts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('На этот день тренировок нет', style: theme.text.s14.w400.secondary),
                  )
                else
                  for (final workout in state.selectedWorkouts)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _workoutCard(workout, state.selectedDate, state),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
    title,
    style: TextStyle(
      fontFamily: 'Sora',
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w700,
      color: UiKitTheme.of(context).textPrimary,
    ),
  );

  Widget _workoutCard(WorkoutSummary workout, DateTime date, HomeViewState state) {
    final theme = UiKitTheme.of(context);
    final details = state.workoutDetails(workout.id);
    final fullWorkout = details?.result?.getSuccess();
    if (fullWorkout != null) {
      final planned = [...fullWorkout.plan]..sort((a, b) => a.position.compareTo(b.position));
      final exercisesById = {for (final exercise in fullWorkout.exercises) exercise.id: exercise};
      final names = [
        for (final item in planned) exercisesById[item.exerciseId]?.name ?? 'Упражнение',
      ];
      final remaining = names.length - 4;
      return UiKitSummaryCard(
        title: workout.title,
        subtitle: _weekday(date),
        chips: ['${planned.length} ${_exerciseLabel(planned.length)}'],
        items: names.take(4).toList(growable: false),
        footer: remaining > 0 ? 'Ещё $remaining' : (names.isEmpty ? 'Упражнений пока нет' : null),
        onTap: () => _openWorkout(workout),
      );
    }
    final failed = details?.isRejected == true || details?.result?.isFailure == true;
    return Material(
      color: theme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openWorkout(workout),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: UiKitTitleSubtitle(title: workout.title, subtitle: _weekday(date))),
                  Icon(Icons.chevron_right, color: theme.textPrimary),
                ],
              ),
              const SizedBox(height: 8),
              if (failed)
                Row(
                  children: [
                    Expanded(child: Text('Не удалось загрузить упражнения', style: theme.text.s14.w400.secondary)),
                    TextButton(
                      onPressed: () => viewModel.loadWorkoutDetails(workout.id),
                      child: const Text('Повторить'),
                    ),
                  ],
                )
              else
                const FitShimmer(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FitShimmerBlock(width: 100, height: 28, radius: 100),
                      SizedBox(height: 24),
                      FitShimmerBlock(width: 190, height: 14),
                      SizedBox(height: 10),
                      FitShimmerBlock(width: 145, height: 14),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _workoutSkeleton() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: UiKitTheme.of(context).overlay,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FitShimmerBlock(width: 180, height: 20),
        SizedBox(height: 12),
        FitShimmerBlock(width: 100, height: 28, radius: 100),
        SizedBox(height: 24),
        FitShimmerBlock(width: 190, height: 14),
        SizedBox(height: 10),
        FitShimmerBlock(width: 145, height: 14),
      ],
    ),
  );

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
