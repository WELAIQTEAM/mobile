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
    this.onTap,
  });

  final String weekday;
  final String day;
  final bool isSelected;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final textStyle = isSelected ? theme.text.s14.w600.primary : theme.text.s14Muted;

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      hint: isToday ? 'Сегодня' : null,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 36,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(weekday, style: textStyle, textAlign: TextAlign.center),
              const SizedBox(height: 2),
              Container(
                width: 36,
                height: 40,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isSelected ? theme.surfaceSelected : theme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected ? Border.all(color: theme.accentBorder, width: 0.4) : null,
                ),
                child: SizedBox.expand(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(day, style: textStyle, textAlign: TextAlign.center),
                      if (isToday)
                        Positioned(
                          bottom: 7,
                          child: Container(
                            width: 12,
                            height: 1,
                            decoration: BoxDecoration(color: theme.accent, borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Calendar day states')
Widget calendarDayItemPreview() {
  return const Material(
    color: Colors.black,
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
