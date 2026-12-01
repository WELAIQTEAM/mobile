import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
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
    required this.markersForDay,
    required this.onSelected,
    required this.onSeeMonth,
  });
  final DateTime start, selected, today;
  final ({bool planned, bool done}) Function(DateTime) markersForDay;
  final VoidCallback onSeeMonth;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('THIS WEEK', style: theme.type.h2.main)),
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: onSeeMonth,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: UiKitGradientSurface(
                      boundedBlur: true,
                      child: InkWell(
                        onTap: onSeeMonth,
                        customBorder: const StadiumBorder(),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 93, minHeight: 34),
                          child: Center(child: Text('See month', style: theme.type.caption.main)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var index = 0; index < DateTime.daysPerWeek; index++)
                Flexible(child: _day(DateTime(start.year, start.month, start.day + index))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _day(DateTime date) {
    final markers = markersForDay(date);
    return CalendarDayItem(
      day: '${date.day}',
      weekday: const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][date.weekday - 1],
      isSelected: DateUtils.isSameDay(selected, date),
      isToday: DateUtils.isSameDay(today, date),
      isPast: date.isBefore(DateUtils.dateOnly(today)),
      planned: markers.planned,
      done: markers.done,
      onTap: () => onSelected(date),
    );
  }
}

@Preview(name: 'Week calendar')
Widget homeWeekPreview() => Material(
  child: HomeWeekCalendar(
    start: DateTime(2025, 6, 9),
    selected: DateTime(2025, 6, 10),
    today: DateTime(2025, 6, 10),
    markersForDay: (d) => (planned: [2, 4, 6].contains(d.weekday), done: d.weekday == 1),
    onSeeMonth: () {},
    onSelected: (_) {},
  ),
);
