import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_calendar.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_statistics.dart';
import 'package:fitai/features/journal/list/workout_journal_view_model.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WorkoutJournalPage extends StatefulWidget with HasInitialParams {
  const WorkoutJournalPage({super.key, required this.initialParams});
  @override
  final WorkoutJournalInitialParams initialParams;
  @override
  State<WorkoutJournalPage> createState() => _WorkoutJournalPageState();
}

class _WorkoutJournalPageState extends State<WorkoutJournalPage>
    with ViewModelStateMixinAuto<WorkoutJournalViewState, WorkoutJournalViewModel, WorkoutJournalPage> {
  @override
  Widget build(BuildContext context) => stateObserver(builder: (context, state) {
    final theme = UiKitTheme.of(context);
    final selected = state.selectedDate;
    final selectedWorkouts = state.workouts.where((workout) => workout.startedAt.toLocal().day == selected.day).toList();
    final otherWorkouts = state.workouts.where((workout) => workout.startedAt.toLocal().day != selected.day).toList();
    final today = DateTime.now();
    final isToday = selected.year == today.year && selected.month == today.month && selected.day == today.day;
    return UiKitScaffold(
      backgroundColor: theme.background,
      appBar: UiKitAppBar(
        onBack: null,
        showBack: false,
        blur: true,
        title: Text('Журнал тренировок', style: theme.text.s28.w700.primary),
      ),
      bodyBuilder: (context, insets) => RefreshIndicator(
        onRefresh: viewModel.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(left: insets.left + 16, right: insets.right + 16, top: insets.top + 8, bottom: insets.bottom + 24),
          children: [
            WorkoutJournalStatistics(
              workouts: state.workouts,
              isAvailable: state.loadStatus.isFulfilled && !state.hasError,
              isLoading: state.loadStatus.isPending || state.loadStatus.isNotStarted,
            ),
            const SizedBox(height: 16),
            WorkoutJournalCalendar(
              selectedDate: selected,
              workoutDays: state.workouts.map((workout) => workout.startedAt.toLocal().day).toSet(),
              onDateSelected: viewModel.selectDate,
              onMonthChanged: viewModel.changeMonth,
            ),
            const SizedBox(height: 24),
            Text('История', style: theme.text.s20.w700.primary),
            const SizedBox(height: 12),
            if (state.loadStatus.isPending && state.workouts.isEmpty)
              const Column(children: [
                UiKitSummaryCardShimmer(),
                SizedBox(height: 8),
                UiKitSummaryCardShimmer(),
              ])
            else ...[
              if (state.hasError || state.loadStatus.isRejected)
                TextButton(onPressed: viewModel.load, child: const Text('Не удалось загрузить журнал. Повторить')),
              if (!state.hasError && !state.loadStatus.isRejected) ...[
                Text(isToday ? 'СЕГОДНЯ' : journalShortDate(selected).toUpperCase(), style: theme.text.s12Muted),
                const SizedBox(height: 4),
                if (selectedWorkouts.isEmpty)
                  Text('Нет завершённых тренировок', style: theme.text.s14.w400.primary)
                else
                  for (final workout in selectedWorkouts) ...[
                    _workoutCard(workout),
                    const SizedBox(height: 8),
                  ],
                if (otherWorkouts.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('ДРУГИЕ ДНИ', style: theme.text.s12Muted),
                  const SizedBox(height: 8),
                  for (final workout in otherWorkouts) ...[
                    _workoutCard(workout),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            ],
          ],
        ),
      ),
    );
  });

  Widget _workoutCard(WorkoutHistory workout) {
    final date = workout.startedAt.toLocal();
    final exercises = [...workout.exercises]
      ..sort((a, b) => (a.position ?? 0x7fffffff).compareTo(b.position ?? 0x7fffffff));
    final duration = workout.duration;
    final volume = workout.volumeKg;
    return UiKitSummaryCard(
      title: workout.title,
      subtitle: '${journalWeekday(date)}, ${date.day}',
      chips: const [],
      chipWidgets: [
        UiKitChip(label: _duration(duration), icon: SvgPicture.asset(Assets.uikit.journalTime.path)),
        if (volume != null) UiKitChip(label: '${journalNumber(volume)} кг', icon: SvgPicture.asset(Assets.uikit.journalWeight.path)),
      ],
      images: muscleImagesForIds(workout.muscleIdsByEngagement),
      items: exercises.take(4).map((exercise) => exercise.name ?? 'Упражнение').toList(growable: false),
      footer: exercises.length > 4 ? 'Ещё ${exercises.length - 4}' : (exercises.isEmpty ? 'Упражнений пока нет' : null),
      onTap: () => viewModel.openDetails(workout.id),
    );
  }

  String _duration(Duration duration) => [
    if (duration.inHours > 0) '${duration.inHours} ч',
    '${duration.inMinutes % 60} мин',
  ].join(' ');
}
