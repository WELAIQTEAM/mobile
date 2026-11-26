import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

const journalMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class WorkoutJournalCalendar extends StatelessWidget {
  const WorkoutJournalCalendar({
    super.key,
    required this.today,
    required this.selectedDate,
    required this.workoutDays,
    required this.onDateSelected,
    required this.onMonthChanged,
    required this.onYear,
  });
  final DateTime today, selectedDate;
  final Set<int> workoutDays;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;
  final VoidCallback onYear;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(selectedDate.year, selectedDate.month);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final rows = ((first.weekday - 1 + days + 6) ~/ 7);
    final month = '${journalMonthNames[first.month - 1]} ${first.year}';

    return WorkoutExerciseSurface(
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _arrow(Icons.chevron_left, 'Previous month', () => onMonthChanged(-1)),
                InkWell(
                  onTap: onYear,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        Text(month.toUpperCase(), style: WorkoutText.stageTitle),
                        const SizedBox(width: 6),
                        Icon(Icons.expand_more, size: 16, color: WorkoutColors.accent),
                      ],
                    ),
                  ),
                ),
                _arrow(Icons.chevron_right, 'Next month', () => onMonthChanged(1)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final day in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                  Flexible(
                    child: SizedBox(
                      width: 40,
                      child: Text(day, textAlign: TextAlign.center, style: WorkoutText.journalWeekday),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (var row = 0; row < rows; row++)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var column = 0; column < 7; column++)
                    Flexible(
                      child: SizedBox(
                        width: 40,
                        child: Builder(
                          builder: (context) {
                            final day = row * 7 + column - first.weekday + 2;
                            if (day < 1 || day > days) return const SizedBox(height: 38);
                            final date = DateTime(first.year, first.month, day);
                            final selected = day == selectedDate.day, worked = workoutDays.contains(day);
                            final number = selected
                                ? WorkoutText.journalSelectedDay
                                : date.isAfter(DateUtils.dateOnly(today))
                                ? WorkoutText.journalFutureDay
                                : worked
                                ? WorkoutText.stageTitle
                                : WorkoutText.journalPastDay;
                            return Semantics(
                              button: true,
                              selected: selected,
                              label: '$day $month${worked ? ', workout' : ''}',
                              child: InkWell(
                                onTap: () => onDateSelected(date),
                                borderRadius: BorderRadius.circular(18),
                                child: SizedBox(
                                  height: 38,
                                  child: Center(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        boxShadow: selected
                                            ? const [BoxShadow(color: WorkoutColors.buttonGlow, blurRadius: 12)]
                                            : null,
                                        color: selected ? WorkoutColors.accent : Colors.transparent,
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                      child: SizedBox(
                                        width: 40,
                                        height: 36,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            Transform.translate(
                                              offset: Offset(0, selected ? 0 : -2),
                                              child: Text('$day', style: number),
                                            ),
                                            if (worked && !selected)
                                              Positioned(
                                                bottom: 4,
                                                child: DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    color: WorkoutColors.accent,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: const SizedBox.square(dimension: 4),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _arrow(IconData icon, String label, VoidCallback onTap) => UiKitGradientSurface(
    child: IconButton(
      tooltip: label,
      icon: Icon(icon, size: 16, color: WorkoutColors.white),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ),
  );
}

@Preview(name: 'Journal month')
Widget journalCalendarPreview() => WorkoutJournalCalendar(
  today: DateTime(2026, 11, 23),
  selectedDate: DateTime(2026, 11, 23),
  workoutDays: const {13, 16, 18, 20},
  onDateSelected: (_) {},
  onMonthChanged: (_) {},
  onYear: () {},
);
