import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_workout_section.dart';
import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/features/journal/list/workout_journal_calendar.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/workout/ui_kit_workout_card.dart';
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
    builder: (_, state) => WorkoutJournalLayout(
      state: state,
      onRefresh: viewModel.load,
      onBack: viewModel.navigateBack,
      onPickDate: viewModel.pickDate,
      onDateSelected: viewModel.selectDate,
      onMonthChanged: viewModel.changeMonth,
      onWorkout: viewModel.openWorkout,
    ),
  );
}

class WorkoutJournalLayout extends StatelessWidget {
  const WorkoutJournalLayout({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onBack,
    required this.onDateSelected,
    required this.onMonthChanged,
    required this.onPickDate,
    required this.onWorkout,
  });
  final WorkoutJournalViewState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onBack, onPickDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<CalendarWorkout> onWorkout;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context), date = state.selectedDate;
    final day = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
    final future = date.isAfter(state.today);
    final entries = state.days[date.day] ?? const <CalendarWorkout>[];
    return UiKitScaffold(
      appBar: UiKitAppBar(
        onBack: onBack,
        toolbarHeight: 84,
        leadingWidth: 72,
        titleSpacing: 0,
        backgroundColor: theme.colors.bgMain,
        backButton: UiKitGradientSurface(
          blur: false,
          child: IconButton(
            tooltip: 'Close calendar',
            style: IconButton.styleFrom(
              fixedSize: const Size.square(44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(Icons.expand_more, color: theme.colors.textMain),
            onPressed: onBack,
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${HomeProgramHeader.title.replaceAll('\n', ' ')} · ${HomeProgramHeader.weekLabel}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.type.overline.accent,
            ),
            const SizedBox(height: 8),
            Text('CALENDAR', style: theme.type.h2.main),
          ],
        ),
        actions: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${state.weeklyDone}', style: theme.type.h3.accent),
                    TextSpan(text: ' / ${HomeProgramHeader.weeklyTarget}', style: theme.type.h4.secondary),
                  ],
                ),
              ),
              Text('this week', style: theme.type.caption.secondary),
            ],
          ),
        ],
      ),
      bodyBuilder: (context, insets) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            left: 16 + insets.left,
            right: 16 + insets.right,
            top: insets.top + 4,
            bottom: insets.bottom + 24,
          ),
          children: [
            WorkoutJournalCalendar(
              today: state.today,
              selectedDate: date,
              daysByNumber: state.days,
              onDateSelected: onDateSelected,
              onMonthChanged: onMonthChanged,
              onPickDate: onPickDate,
            ),
            const SizedBox(height: 32),
            Text(
              '$day, ${journalMonthNames[date.month - 1].substring(0, 3)} ${date.day}'.toUpperCase(),
              style: theme.type.overline.secondary,
            ),
            const SizedBox(height: 8),
            for (final (index, w) in entries.indexed) ...[
              if (index > 0) const SizedBox(height: 8),
              if (w.done)
                UiKitWorkoutCard.completed(day: 'Done', title: w.title, summary: w.summary, onTap: () => onWorkout(w))
              else
                _PlannedCard(
                  workout: w,
                  today: DateUtils.isSameDay(date, state.today),
                  onTap: future ? null : () => onWorkout(w),
                ),
            ],
            if (entries.isEmpty && state.loadStatus.isFulfilled) HomeEmptyWorkoutCard(day: date, today: state.today),
            if (future && entries.any((w) => !w.done))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'You can start it on $day. That day we’ll also show other available workouts.',
                  style: theme.type.caption.secondary,
                ),
              ),
            if (state.loadStatus.isRejected) TextButton(onPressed: onRefresh, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _PlannedCard extends StatelessWidget {
  const _PlannedCard({required this.workout, required this.today, required this.onTap});
  final CalendarWorkout workout;
  final bool today;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Material(
      color: t.colors.bgSecondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: t.colors.borderMain),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: today ? 'TODAY' : 'PLANNED', style: t.type.overline.accent),
                          TextSpan(text: ' · ${workout.summary}', style: t.type.caption.secondary),
                        ],
                      ),
                    ),
                    Text(workout.title.toUpperCase(), style: t.type.h4.main),
                    if (workout.muscles.isNotEmpty)
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final name in workout.muscles.take(2))
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: t.colors.bgAccentSubtle,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                child: Text(name, style: t.type.caption.accent),
                              ),
                            ),
                          if (workout.muscles.length > 2)
                            Text('+ ${workout.muscles.skip(2).join(', ')}', style: t.type.caption.secondary),
                        ],
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: t.colors.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
