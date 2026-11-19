import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutJournalCalendar extends StatelessWidget {
  const WorkoutJournalCalendar({
    super.key,
    required this.selectedDate,
    required this.workoutDays,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  final DateTime selectedDate;
  final Set<int> workoutDays;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final first = DateTime(selectedDate.year, selectedDate.month);
    final days = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    final slots = ((first.weekday - 1 + days + 6) ~/ 7) * 7;
    final today = DateTime.now();
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 15, bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.accent.withValues(alpha: 0.12)),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [theme.background.withValues(alpha: 0.12), theme.accent.withValues(alpha: 0.12)],
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _arrow(context, Icons.chevron_left, () => onMonthChanged(-1)),
              Text(journalMonth(first), style: theme.text.s16.w600.primary),
              _arrow(context, Icons.chevron_right, () => onMonthChanged(1)),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: [
            for (final day in const ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'])
              Expanded(child: Center(child: Text(day, style: theme.text.s12Muted))),
          ]),
          const SizedBox(height: 4),
          for (var row = 0; row < slots ~/ 7; row++)
            Row(children: [
              for (var column = 0; column < 7; column++)
                Expanded(child: Builder(builder: (context) {
                  final day = row * 7 + column - first.weekday + 2;
                  if (day < 1 || day > days) return const SizedBox(height: 40);
                  final date = DateTime(first.year, first.month, day);
                  final selected = day == selectedDate.day;
                  final future = date.isAfter(DateTime(today.year, today.month, today.day));
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: '$day ${journalMonth(first)}${workoutDays.contains(day) ? ', тренировка' : ''}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onDateSelected(date),
                      child: SizedBox(height: 40, child: Center(child: SizedBox(
                        width: 36,
                        height: 36,
                        child: DecoratedBox(
                          decoration: selected ? BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.accent.withValues(alpha: 0.1),
                            border: Border.all(color: theme.accent.withValues(alpha: 0.4)),
                          ) : const BoxDecoration(),
                          child: Stack(alignment: Alignment.center, children: [
                            Text('$day', style: theme.text.s16.w400.primary.copyWith(color: future ? theme.textMuted : theme.textPrimary)),
                            if (workoutDays.contains(day))
                              Positioned(
                                bottom: 2,
                                child: Container(width: 16, height: 2, decoration: BoxDecoration(color: theme.accent, borderRadius: BorderRadius.circular(2))),
                              ),
                          ]),
                        ),
                      ))),
                    ),
                  );
                })),
            ]),
        ],
      ),
    );
  }

  Widget _arrow(BuildContext context, IconData icon, VoidCallback onTap) {
    final theme = UiKitTheme.of(context);
    return Material(
      color: theme.overlayBright,
      shape: const CircleBorder(),
      child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: SizedBox(
        width: 32, height: 32, child: Icon(icon, size: 20, color: theme.textPrimary),
      )),
    );
  }
}
