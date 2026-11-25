import 'package:fitai/features/journal/journal_typography.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
    final t = UiKitTheme.of(context);
    final first = DateTime(selectedDate.year, selectedDate.month);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final rows = ((first.weekday - 1 + days + 6) ~/ 7);
    final month = '${journalMonthNames[first.month - 1]} ${first.year}';

    return UiKitGradientSurface(
      radius: 20,
      panel: true,
      child: Padding(
        padding: const EdgeInsets.only(left: 13, right: 13, top: 13, bottom: 13),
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
                        Text(month.toUpperCase(), style: t.text.stageTitle),
                        const SizedBox(width: 6),
                        Icon(Icons.expand_more, size: 16, color: t.accent),
                      ],
                    ),
                  ),
                ),
                _arrow(Icons.chevron_right, 'Next month', () => onMonthChanged(1)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final day in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                  Expanded(
                    child: Text(day, textAlign: TextAlign.center, style: t.text.workoutSetColumn),
                  ),
              ],
            ),
            const SizedBox(height: 9),
            for (var row = 0; row < rows; row++)
              Row(
                children: [
                  for (var column = 0; column < 7; column++)
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final day = row * 7 + column - first.weekday + 2;
                          if (day < 1 || day > days) return const SizedBox(height: 38);
                          final date = DateTime(first.year, first.month, day);
                          final selected = day == selectedDate.day, worked = workoutDays.contains(day);
                          final number = selected
                              ? t.text.glowingButtonLabel
                              : date.isAfter(DateUtils.dateOnly(today))
                              ? t.text.journalFutureDay
                              : worked
                              ? t.text.stageTitle
                              : t.text.progressUnit;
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
                                      color: selected ? t.accent : Colors.transparent,
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: SizedBox(
                                      width: 40,
                                      height: 34,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Text('$day', style: number),
                                          if (worked && !selected)
                                            Positioned(
                                              bottom: 1,
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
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
      icon: Icon(icon, size: 16),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ),
  );
}
