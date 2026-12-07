import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_initial_params.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_presentation_view_state.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_view_model.dart';
import 'package:fitai/features/journal/list/workout_journal_calendar.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class AllWorkoutsPage extends StatefulWidget with HasInitialParams {
  const AllWorkoutsPage({super.key, required this.initialParams});
  @override
  final AllWorkoutsInitialParams initialParams;
  @override
  State<AllWorkoutsPage> createState() => _AllWorkoutsPageState();
}

class _AllWorkoutsPageState extends State<AllWorkoutsPage>
    with ViewModelStateMixinAuto<AllWorkoutsViewState, AllWorkoutsViewModel, AllWorkoutsPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (_, s) => AllWorkoutsLayout(
      state: s,
      onBack: viewModel.back,
      onRefresh: viewModel.refresh,
      onWorkout: viewModel.openWorkout,
      onMonthChanged: viewModel.changeMonth,
      onPickDate: viewModel.pickDate,
      onDateSelected: viewModel.selectDate,
    ),
  );
}

class AllWorkoutsLayout extends StatelessWidget {
  const AllWorkoutsLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRefresh,
    required this.onWorkout,
    required this.onMonthChanged,
    required this.onPickDate,
    required this.onDateSelected,
  });
  final AllWorkoutsViewState state;
  final VoidCallback onBack, onPickDate;
  final Future<void> Function() onRefresh;
  final ValueChanged<HistoryRow> onWorkout;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), month = state.month, today = state.today;
    final current = DateUtils.isSameMonth(state.selectedDate, today);
    final bar = UiKitAppBar(
      onBack: onBack,
      backgroundColor: t.transparent,
      leadingWidth: 72,
      backButton: UiKitIconButton(
        dimension: 44,
        blur: false,
        iconAsset: Assets.uikit.chevronRight.path,
        label: 'Back',
        onPressed: onBack,
      ),
      titleSpacing: 0,
      toolbarHeight: 78 + (MediaQuery.textScalerOf(context).scale(32) - 32).clamp(0.0, double.infinity),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text('HISTORY', style: t.type.overline.accent),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('ALL WORKOUTS', style: t.type.h2.main),
          ),
        ],
      ),
      actions: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text.rich(
              TextSpan(
                text: month == null ? '—' : '${month.completed.length}',
                style: t.type.h3.accent,
                children: [if (month != null) TextSpan(text: ' / ${month.total}', style: t.type.h4.secondary)],
              ),
            ),
            Text(
              current ? 'this month' : journalMonthNames[state.selectedDate.month - 1],
              style: t.type.caption.secondary,
            ),
          ],
        ),
      ],
    );
    return UiKitScaffold(
      appBar: PreferredSize(
        preferredSize: bar.preferredSize,
        child: ClipRect(
          child: Stack(fit: StackFit.expand, children: [const ProgressBackdrop(), bar]),
        ),
      ),
      bodyBuilder: (_, insets) => Stack(
        children: [
          const ProgressBackdrop(),
          RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                top: insets.top + 4,
                left: insets.left + 16,
                right: insets.right + 16,
                bottom: insets.bottom + 32,
              ),
              children: [
                WorkoutJournalCalendar(
                  flat: true,
                  today: today,
                  selectedDate: state.selectedDate,
                  daysByNumber: month?.days ?? const {},
                  onDateSelected: onDateSelected,
                  onMonthChanged: onMonthChanged,
                  onPickDate: onPickDate,
                ),
                const SizedBox(height: 32),
                Text(
                  current
                      ? 'DONE THIS MONTH'
                      : 'DONE IN ${journalMonthNames[state.selectedDate.month - 1].toUpperCase()}',
                  style: t.type.overline.secondary,
                ),
                const SizedBox(height: 8),
                if (month != null && month.completed.isEmpty)
                  Text('No completed workouts this month.', style: t.type.bodySmall.secondary),
                for (final (i, row) in (month?.completed ?? const <HistoryRow>[]).indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  UiKitWorkoutCard.completed(
                    day:
                        '${DateUtils.isSameDay(row.date, today) ? 'Today · ' : ''}${progressDays[row.date.weekday - 1]}, ${progressMonths[row.date.month - 1]} ${row.date.day}',
                    title: row.workout.title,
                    summary: row.workout.summary,
                    onTap: () => onWorkout(row),
                  ),
                ],
                if (state.failed) TextButton(onPressed: onRefresh, child: const Text('Retry')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
