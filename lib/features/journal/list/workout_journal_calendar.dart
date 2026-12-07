import 'package:fitai/uikit/components/statistics/ui_kit_panel.dart';
import 'dart:math' as math;

import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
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
    this.flat = false,
    required this.today,
    required this.selectedDate,
    required this.daysByNumber,
    required this.onDateSelected,
    required this.onMonthChanged,
    required this.onPickDate,
  });
  final bool flat;
  final DateTime today, selectedDate;
  final Map<int, List<CalendarWorkout>> daysByNumber;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onMonthChanged;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final first = DateTime(selectedDate.year, selectedDate.month);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final rows = ((first.weekday - 1 + days + 6) ~/ 7);
    final month = '${journalMonthNames[first.month - 1]} ${first.year}';

    final content = Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _arrow(theme.colors.textMain, Icons.chevron_left, 'Previous month', () => onMonthChanged(-1)),
              InkWell(
                onTap: onPickDate,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Text(journalMonthNames[first.month - 1].toUpperCase(), style: theme.type.h4.main),
                      const SizedBox(width: 6),
                      Icon(Icons.expand_more, size: 16, color: theme.colors.textAccent),
                    ],
                  ),
                ),
              ),
              _arrow(theme.colors.textMain, Icons.chevron_right, 'Next month', () => onMonthChanged(1)),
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
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 16),
                      child: Center(
                        child: Text(day, textAlign: TextAlign.center, style: theme.type.caption.secondary),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < rows; row++) ...[
            if (row > 0) const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var column = 0; column < 7; column++)
                  Flexible(
                    child: SizedBox(
                      width: 40,
                      child: _day(context, first, row * 7 + column - first.weekday + 2, days, month),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return flat ? UiKitPanel(child: content) : WorkoutExerciseSurface(radius: 24, child: content);
  }

  Widget _day(BuildContext context, DateTime first, int day, int days, String month) {
    if (day < 1 || day > days) return const SizedBox(height: 36);
    final theme = UiKitTheme.of(context);
    final date = DateTime(first.year, first.month, day);
    final selected = day == selectedDate.day, entries = daysByNumber[day];
    final isToday = DateUtils.isSameDay(date, today);
    final hasWorkout = entries?.isNotEmpty ?? false;
    final planned = hasWorkout && !isToday && !entries!.any((w) => w.done);
    final markerColor = isToday ? theme.colors.textOnAccent : theme.colors.bgAccent;
    final number = isToday
        ? theme.type.h4.onAccent
        : selected || hasWorkout
        ? theme.type.h4.main
        : theme.type.h4.secondary;
    final content = SizedBox(
      height: 36,
      width: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (selected || isToday)
            Positioned.fill(
              child: Ink(
                decoration: ShapeDecoration(
                  color: isToday ? theme.colors.bgAccent : theme.colors.bgAccentSubtle,
                  shadows: isToday ? [theme.selectedDayGlow] : null,
                  shape: StadiumBorder(side: isToday ? BorderSide.none : BorderSide(color: theme.colors.borderAccent)),
                ),
              ),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$day', maxLines: 1, style: number),
                ),
              ),
              if (planned)
                CustomPaint(size: const Size.square(7), painter: _PlannedMarker(markerColor))
              else
                SizedBox.square(
                  dimension: 4,
                  child: selected || hasWorkout
                      ? DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, color: markerColor),
                        )
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
    final button = InkWell(
      customBorder: const StadiumBorder(),
      onTap: () => onDateSelected(date),
      child: content,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: '$day $month${entries != null ? ', workout' : ''}',
      child: button,
    );
  }

  Widget _arrow(Color color, IconData icon, String label, VoidCallback onTap) => UiKitGradientSurface(
    blur: false,
    child: IconButton(
      tooltip: label,
      icon: Icon(icon, size: 16, color: color),
      onPressed: onTap,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    ),
  );
}

class _PlannedMarker extends CustomPainter {
  const _PlannedMarker(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    final bounds = (Offset.zero & size).deflate(paint.strokeWidth / 2);
    const step = 2 * math.pi / 6;
    for (var i = 0; i < 6; i++) {
      canvas.drawArc(bounds, i * step, step * .53, false, paint);
    }
  }

  @override
  bool shouldRepaint(_PlannedMarker old) => color != old.color;
}

@Preview(name: 'Journal month')
Widget journalCalendarPreview() => WorkoutJournalCalendar(
  today: DateTime(2026, 11, 23),
  selectedDate: DateTime(2026, 11, 23),
  daysByNumber: const {},
  onDateSelected: (_) {},
  onMonthChanged: (_) {},
  onPickDate: () {},
);
