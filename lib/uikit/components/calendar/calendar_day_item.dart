import 'dart:math' as math;

import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class CalendarDayItem extends StatelessWidget {
  const CalendarDayItem({
    super.key,
    required this.weekday,
    required this.day,
    required this.isSelected,
    this.isToday = false,
    this.isPast = false,
    this.planned = false,
    this.done = false,
    this.onTap,
  });

  final String weekday;
  final String day;
  final bool isSelected;
  final bool isToday;
  final bool isPast;
  final bool planned, done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final weekdayStyle = isSelected
        ? theme.type.overline.onAccent
        : isToday
        ? theme.type.overline.accent
        : theme.type.overline.secondary;
    final radius = BorderRadius.circular(100);
    final marker = isSelected ? colors.textOnAccent : colors.bgAccent;
    final item = Semantics(
      button: onTap != null,
      selected: isSelected,
      hint: isToday ? 'Сегодня' : null,
      child: Material(
        color: isSelected ? colors.bgAccent : colors.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isToday && !isSelected ? BorderSide(color: colors.borderAccent) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 76,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                Text(weekday.toUpperCase(), style: weekdayStyle),
                Text(
                  day,
                  style: isSelected
                      ? theme.type.h3.onAccent
                      : isPast
                      ? theme.type.h3.secondary
                      : theme.type.h3.main,
                ),
                CustomPaint(
                  size: const Size.square(8),
                  painter: planned || done ? _DayMarker(marker, planned: planned, done: done) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: isSelected ? [theme.selectedDayGlow] : null),
      child: item,
    );
  }
}

class _DayMarker extends CustomPainter {
  const _DayMarker(this.color, {required this.planned, required this.done});
  final Color color;
  final bool planned, done;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()..color = color;
    if (done) canvas.drawCircle(center, 3, paint);
    if (planned) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      final ring = Rect.fromCircle(center: center, radius: 3.5);
      const step = 2 * math.pi / 8;
      for (var i = 0; i < 8; i++) {
        canvas.drawArc(ring, i * step, step / 2, false, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DayMarker old) => color != old.color || planned != old.planned || done != old.done;
}

@Preview(name: 'Calendar day states')
Widget calendarDayItemPreview() {
  return const UiKitPreviewBackground(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CalendarDayItem(weekday: 'Mon', day: '9', isSelected: false, isToday: true),
          SizedBox(width: 8),
          CalendarDayItem(weekday: 'Tue', day: '10', isSelected: true),
          SizedBox(width: 8),
          CalendarDayItem(weekday: 'Wed', day: '11', isSelected: true, isToday: true),
          SizedBox(width: 8),
          CalendarDayItem(weekday: 'Thu', day: '12', isSelected: false),
        ],
      ),
    ),
  );
}
