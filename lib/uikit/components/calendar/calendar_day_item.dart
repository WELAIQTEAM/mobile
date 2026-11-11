import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class CalendarDayItem extends StatelessWidget {
  const CalendarDayItem({
    super.key,
    required this.weekday,
    required this.day,
    required this.isSelected,
    this.onTap,
  });

  final String weekday;
  final String day;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final textStyle = isSelected ? theme.text.s14.w400.primary : theme.text.s14.w400.secondary;

    return Semantics(
      button: onTap != null,
      selected: isSelected,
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
                ),
                child: Text(day, style: textStyle, textAlign: TextAlign.center),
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
          CalendarDayItem(weekday: 'Mon', day: '9', isSelected: false),
          SizedBox(width: 8),
          CalendarDayItem(weekday: 'Tue', day: '10', isSelected: true),
        ],
      ),
    ),
  );
}
