import 'dart:math' as math;

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeWeekCalendar extends StatelessWidget {
  const HomeWeekCalendar({
    super.key,
    required this.start,
    required this.selected,
    required this.today,
    required this.hasWorkout,
    required this.onSelected,
  });
  final DateTime start, selected, today;
  final bool Function(DateTime) hasWorkout;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('THIS WEEK', style: theme.text.sectionTitle),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 76,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gap = math.max(6.0, (constraints.maxWidth - 32 - 7 * 44) / 6);
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                clipBehavior: Clip.none,
                itemBuilder: (context, index) {
                  final date = DateTime(start.year, start.month, start.day + index);
                  final active = DateUtils.isSameDay(selected, date);
                  final past = date.isBefore(DateUtils.dateOnly(today));
                  final weekday = const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][date.weekday - 1];
                  return Padding(
                    padding: EdgeInsets.only(right: index % 7 == 6 ? 32 : gap),
                    child: SizedBox(
                      width: 44,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: active
                              ? [BoxShadow(color: theme.accent.withValues(alpha: .55), blurRadius: 11)]
                              : null,
                        ),
                        child: Material(
                          color: active ? theme.accent : theme.calendarSurface,
                          borderRadius: BorderRadius.circular(22),
                          clipBehavior: Clip.antiAlias,
                          child: Semantics(
                            selected: active,
                            button: true,
                            hint: DateUtils.isSameDay(date, today) ? 'Today' : null,
                            child: InkWell(
                              onTap: () => onSelected(date),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(weekday, style: theme.text.calendarWeekday(active)),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${date.day}',
                                    style: theme.text.calendarNumber(selected: active, past: past),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: !hasWorkout(date)
                                          ? Colors.transparent
                                          : active
                                          ? Colors.black
                                          : past
                                          ? theme.textSecondary
                                          : theme.accent,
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
              );
            },
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Week calendar')
Widget homeWeekPreview() => Material(
  child: HomeWeekCalendar(
    start: DateTime(2025, 6, 9),
    selected: DateTime(2025, 6, 10),
    today: DateTime(2025, 6, 10),
    hasWorkout: (d) => d.weekday.isOdd,
    onSelected: (_) {},
  ),
);
