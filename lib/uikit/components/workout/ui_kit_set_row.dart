import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitSetRow extends StatelessWidget {
  const UiKitSetRow({
    super.key,
    required this.number,
    required this.repetitions,
    required this.weight,
    required this.isActive,
    required this.isDone,
    required this.onRepetitionsChanged,
    required this.onWeightChanged,
    required this.onComplete,
    this.isBusy = false,
  });

  final int number;
  final int repetitions;
  final int weight;
  final bool isActive;
  final bool isDone;
  final bool isBusy;
  final ValueChanged<int> onRepetitionsChanged;
  final ValueChanged<int> onWeightChanged;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final enabled = isActive && !isBusy;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 289),
      child: Row(
      children: [
        Expanded(
          flex: 75,
          child: Padding(
            padding: const EdgeInsets.only(left: 19),
            child: Text('$number', style: theme.text.s16.w400.secondary),
          ),
        ),
        Expanded(
          flex: 94,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _SetNumberField(
              value: repetitions,
              enabled: enabled,
              label: 'Повторения подхода $number',
              onChanged: onRepetitionsChanged,
            ),
          ),
        ),
        Expanded(
          flex: 88,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _SetNumberField(
              value: weight,
              enabled: enabled,
              label: 'Вес подхода $number',
              onChanged: onWeightChanged,
            ),
          ),
        ),
        SizedBox.square(
          dimension: 32,
          child: Opacity(
            opacity: !isDone && (!isActive || isBusy) ? 0.4 : 1,
            child: CustomPaint(
              foregroundPainter: isDone || isActive ? null : _DashedOutline(theme.textSecondary),
              child: Material(
                color: isDone ? theme.accent : isActive ? theme.textPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: enabled ? onComplete : null,
                  child: Icon(
                    Icons.check,
                    size: 24,
                    color: isDone || isActive ? theme.textOnAccent : theme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      ),
    );
  }
}

class _DashedOutline extends CustomPainter {
  const _DashedOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)));
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 4) {
        canvas.drawPath(metric.extractPath(start, (start + 2).clamp(0.0, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOutline oldDelegate) => color != oldDelegate.color;
}

class _SetNumberField extends StatelessWidget {
  const _SetNumberField({required this.value, required this.enabled, required this.label, required this.onChanged});
  final int value;
  final bool enabled;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return SizedBox(
      width: 64,
      height: 32,
      child: TextFormField(
        key: ValueKey('$label-$enabled'),
        initialValue: '$value',
        enabled: enabled,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: theme.text.s16.w400.secondary,
        scrollPadding: const EdgeInsets.only(bottom: 100),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          filled: true,
          fillColor: theme.overlayBright,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: theme.accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: theme.accent),
          ),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          semanticCounterText: label,
        ),
        onChanged: (text) {
          final number = int.tryParse(text);
          if (number != null) onChanged(number);
        },
      ),
    );
  }
}

@Preview(name: 'Workout set rows')
Widget uiKitSetRowPreview() => Builder(
  builder: (context) => Material(
    color: UiKitTheme.of(context).surface,
    child: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < 3; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            UiKitSetRow(
              number: index + 1,
              repetitions: 12,
              weight: 20,
              isActive: index == 1,
              isDone: index == 0,
              onRepetitionsChanged: (_) {},
              onWeightChanged: (_) {},
              onComplete: () {},
            ),
          ],
        ],
      ),
    ),
  ),
);
