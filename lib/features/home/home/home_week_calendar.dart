import 'dart:math' as math;

import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('THIS WEEK', style: UiKitTheme.of(context).type.h2.main),
        ),
        const SizedBox(height: 8),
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
                    padding: EdgeInsets.only(right: gap),
                    child: CalendarDayItem(
                      day: '${date.day}',
                      weekday: weekday,
                      isSelected: active,
                      isToday: DateUtils.isSameDay(date, today),
                      isPast: past,
                      hasWorkout: hasWorkout(date),
                      onTap: () => onSelected(date),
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
