import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_calendar.dart';
import 'package:fitai/features/journal/list/workout_journal_card.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_statistics.dart';
import 'package:fitai/features/journal/list/workout_journal_view_model.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_summary_card_shimmer.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final t = UiKitTheme.of(context);
      final date = state.selectedDate;
      final month = state.workouts.where((w) => DateUtils.isSameMonth(w.startedAt.toLocal(), date));
      final selected = month.where((w) => DateUtils.isSameDay(w.startedAt.toLocal(), date));
      final others = month.where((w) => !DateUtils.isSameDay(w.startedAt.toLocal(), date));
      final first = state.workouts.isEmpty ? null : state.workouts.last.startedAt.toLocal();
      final since = first == null
          ? 'ALL TIME'
          : 'ALL TIME · SINCE ${journalMonthNames[first.month - 1].substring(0, 3)} ${first.year}'.toUpperCase();
      Widget card(WorkoutHistory w) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: WorkoutJournalCard(workout: w, onTap: () => viewModel.openDetails(w.id)),
      );
      return UiKitScaffold(
        backgroundColor: t.workoutHeaderSurface,
        bodyBuilder: (context, insets) => RefreshIndicator(
          onRefresh: viewModel.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: insets.left + 16,
              right: insets.right + 16,
              top: insets.top + 12,
              bottom: insets.bottom + 24,
            ),
            children: [
              Text(since, style: t.text.videoEyebrow),
              const SizedBox(height: 4),
              Text('JOURNAL', style: t.text.progressHero),
              const SizedBox(height: 16),
              WorkoutJournalStatistics(
                workouts: state.workouts,
                records: state.personalRecords,
                isAvailable: state.loadStatus.isFulfilled && !state.hasError,
                isLoading: state.loadStatus.isPending || state.loadStatus.isNotStarted,
              ),
              const SizedBox(height: 16),
              WorkoutJournalCalendar(
                today: state.today,
                selectedDate: date,
                workoutDays: month.map((w) => w.startedAt.toLocal().day).toSet(),
                onDateSelected: viewModel.selectDate,
                onMonthChanged: viewModel.changeMonth,
                onYear: viewModel.selectYear,
              ),
              const SizedBox(height: 32),
              Text('HISTORY', style: t.text.sectionTitle),
              const SizedBox(height: 12),
              if (state.loadStatus.isPending && state.workouts.isEmpty)
                const UiKitSummaryCardShimmer()
              else if (state.hasError || state.loadStatus.isRejected)
                TextButton(onPressed: viewModel.load, child: const Text('Could not load journal. Retry'))
              else ...[
                Text(
                  '${journalEditorDate(date)}${DateUtils.isSameDay(date, state.today) ? ' · Today' : ''}'.toUpperCase(),
                  style: t.text.phaseLabel,
                ),
                const SizedBox(height: 12),
                if (selected.isEmpty)
                  UiKitGradientSurface(
                    panel: true,
                    radius: 20,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 21, horizontal: 12),
                      child: Column(
                        children: [
                          Text('No workout on this day', style: t.text.completionBody),
                          const SizedBox(height: 4),
                          Text(
                            'Pick a highlighted date or scroll your history',
                            textAlign: TextAlign.center,
                            style: t.text.caption,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...selected.map(card),
                if (others.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('EARLIER', style: t.text.phaseLabel),
                  const SizedBox(height: 12),
                  ...others.map(card),
                ],
              ],
            ],
          ),
        ),
      );
    },
  );
}
