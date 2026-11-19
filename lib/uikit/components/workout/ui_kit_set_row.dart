import 'package:fitai/gen/assets.gen.dart';
import 'dart:math' as math;

import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/widget_previews.dart';

class UiKitSetRow extends StatelessWidget {
  const UiKitSetRow({
    super.key,
    required this.number,
    required int repetitions,
    required int weight,
    required this.target,
    required this.isActive,
    required ValueChanged<int> onRepetitionsChanged,
    required ValueChanged<int> onWeightChanged,
    required this.onComplete,
    this.isBusy = false,
  }) : isDone = false,
       isSkipped = false,
       repetitions = repetitions,
       weight = weight,
       onRepetitionsChanged = onRepetitionsChanged,
       onWeightChanged = onWeightChanged,
       firstValue = null,
       secondValue = null;

  const UiKitSetRow.completed({
    super.key,
    required this.number,
    required this.target,
    required this.firstValue,
    required this.secondValue,
  }) : isDone = true,
       isSkipped = false,
       repetitions = null,
       weight = null,
       isActive = false,
       isBusy = false,
       onRepetitionsChanged = null,
       onWeightChanged = null,
       onComplete = null;

  const UiKitSetRow.skipped({
    super.key,
    required this.number,
    required this.target,
    this.firstValue,
    this.secondValue,
  }) : isDone = false,
       isSkipped = true,
       repetitions = null,
       weight = null,
       isActive = false,
       isBusy = false,
       onRepetitionsChanged = null,
       onWeightChanged = null,
       onComplete = null;

  final int number;
  final int? repetitions;
  final int? weight;
  final String target;
  final bool isDone;
  final bool isSkipped;
  final String? firstValue;
  final String? secondValue;
  final bool isActive;
  final bool isBusy;
  final ValueChanged<int>? onRepetitionsChanged;
  final ValueChanged<int>? onWeightChanged;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final enabled = isActive && !isBusy;
    Widget completedValue(String? text) => Opacity(
      opacity: text == null ? 0.2 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(color: theme.successSurface, borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: Text(text ?? '—', style: theme.successValueText, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
    Widget skippedValue(String? text) => DecoratedBox(
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border.all(color: theme.destructive),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          text ?? '—',
          style: theme.text.s16.w400.primary.copyWith(color: theme.textMuted, height: 1),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    return Semantics(
      label: isSkipped ? 'Подход $number пропущен' : null,
      child: _SetColumns(
        height: 28,
        number: Text(
          '$number',
          textAlign: TextAlign.center,
          style: isSkipped ? theme.text.s14Muted : theme.text.s14.w400.primary,
        ),
        target: Text(
          target,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: isSkipped ? theme.text.s14Muted : theme.text.s14.w400.primary,
        ),
        weight: isSkipped
            ? skippedValue(firstValue)
            : isDone
            ? completedValue(firstValue)
            : _SetNumberField(
                value: weight!,
                enabled: enabled,
                label: 'Вес подхода $number',
                onChanged: onWeightChanged!,
              ),
        repetitions: isSkipped
            ? skippedValue(secondValue)
            : isDone
            ? completedValue(secondValue)
            : _SetNumberField(
                value: repetitions!,
                enabled: enabled,
                label: 'Повторения подхода $number',
                onChanged: onRepetitionsChanged!,
              ),
        action: isSkipped
            ? SizedBox.square(
                dimension: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(8)),
                  child: Center(
                    child: SvgPicture.asset(
                      Assets.uikit.iconSkippedSet.path,
                      colorFilter: ColorFilter.mode(theme.textMuted, BlendMode.srcIn),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              )
            : isDone
            ? SizedBox.square(
                dimension: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: theme.successSurface, borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.check, size: 20, color: theme.success),
                ),
              )
            : UiKitIconButton(
                iconAsset: Assets.uikit.iconCheck.path,
                label: 'Записать подход $number',
                onPressed: enabled ? onComplete : null,
                variant: UiKitIconButtonVariant.square,
              ),
      ),
    );
  }
}

@Preview(name: 'Completed workout set')
Widget uiKitCompletedSetRowPreview() => const SizedBox(
  width: 350,
  child: UiKitSetRow.completed(number: 1, target: '72 кг × 10', firstValue: '72', secondValue: '10'),
);

@Preview(name: 'Skipped workout set')
Widget uiKitSkippedSetRowPreview() => const SizedBox(
  width: 350,
  child: UiKitSetRow.skipped(number: 3, target: '72 кг × 10', firstValue: '72', secondValue: '10'),
);

class UiKitSetRowHeader extends StatelessWidget {
  const UiKitSetRowHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = UiKitTheme.of(context).text.s12.w400.secondary;
    return _SetColumns(
      height: 16,
      number: OverflowBox(
        alignment: Alignment.centerLeft,
        maxWidth: 50,
        child: Text('Подход', style: style, softWrap: false),
      ),
      target: Text('Цель', style: style, textAlign: TextAlign.center),
      weight: Text('Вес, кг', style: style, textAlign: TextAlign.center),
      repetitions: Text('Повтор', style: style, textAlign: TextAlign.center),
      action: const SizedBox.shrink(),
    );
  }
}

class UiKitSetLog extends StatelessWidget {
  const UiKitSetLog({
    super.key,
    required this.rows,
    this.showRest = false,
    this.restLabel = 'Отдых',
    this.onRest,
    required this.onAddSet,
  });

  final List<Widget> rows;
  final bool showRest;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback onAddSet;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const UiKitSetRowHeader(),
      const SizedBox(height: 4),
      for (var index = 0; index < rows.length; index++) ...[
        if (index > 0) const SizedBox(height: 8),
        rows[index],
      ],
      const SizedBox(height: 8),
      _UiKitSetActions(showRest: showRest, restLabel: restLabel, onRest: onRest, onAddSet: onAddSet),
    ],
  );
}

class _UiKitSetActions extends StatelessWidget {
  const _UiKitSetActions({this.showRest = false, this.restLabel = 'Отдых', this.onRest, required this.onAddSet});

  final bool showRest;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback onAddSet;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    Widget button({required Widget child, required VoidCallback? onTap, required double minWidth}) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: 32),
      child: Material(
        color: theme.surfaceSelected,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: child,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.hasBoundedWidth ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
        final width = math.max(availableWidth, 290.0);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: width == availableWidth ? const NeverScrollableScrollPhysics() : null,
          child: SizedBox(
            width: width,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showRest) ...[
                  button(
                    minWidth: 80,
                    onTap: onRest,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(Assets.uikit.iconRest.path),
                        const SizedBox(width: 4),
                        Text(restLabel, style: theme.text.s12.w400.accent),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                button(
                  minWidth: 112,
                  onTap: onAddSet,
                  child: Text('Добавить подход', textAlign: TextAlign.center, style: theme.text.s12.w400.accent),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SetColumns extends StatelessWidget {
  const _SetColumns({
    required this.height,
    required this.number,
    required this.target,
    required this.weight,
    required this.repetitions,
    required this.action,
  });

  final double height;
  final Widget number;
  final Widget target;
  final Widget weight;
  final Widget repetitions;
  final Widget action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = constraints.hasBoundedWidth ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
      final width = math.max(availableWidth, 290.0);
      final fieldWidth = math.max(72.0, (width - 96) * 72 / 255);
      return SizedBox(
        height: height,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: width == availableWidth ? const NeverScrollableScrollPhysics() : null,
          child: SizedBox(
            width: width,
            child: Row(
              children: [
                SizedBox(width: 20, child: number),
                const SizedBox(width: 12),
                Expanded(child: target),
                const SizedBox(width: 12),
                SizedBox(width: fieldWidth, child: weight),
                const SizedBox(width: 12),
                SizedBox(width: fieldWidth, child: repetitions),
                const SizedBox(width: 12),
                SizedBox(width: 28, child: action),
              ],
            ),
          ),
        ),
      );
    },
  );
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
      height: 28,
      child: Semantics(
        label: label,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.surface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            key: ValueKey('$label-$enabled'),
            initialValue: '$value',
            enabled: enabled,
            keyboardType: TextInputType.number,
            expands: true,
            maxLines: null,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            style: (enabled ? theme.text.s16.w400.primary : theme.text.s16.w400.secondary).copyWith(height: 1),
            scrollPadding: const EdgeInsets.only(bottom: 100),
            decoration: InputDecoration(
              isCollapsed: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              filled: false,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: theme.accent),
              ),
              disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            ),
            onChanged: (text) {
              final number = int.tryParse(text);
              if (number != null) onChanged(number);
            },
          ),
        ),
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
          const UiKitSetRowHeader(),
          const SizedBox(height: 4),
          for (var index = 0; index < 3; index++) ...[
            if (index > 0) const SizedBox(height: 8),
            if (index == 0)
              const UiKitSetRow.completed(number: 1, target: '20 кг × 12', firstValue: '20', secondValue: '12')
            else
              UiKitSetRow(
                number: index + 1,
                repetitions: 12,
                weight: 20,
                target: '20 кг × 12',
                isActive: index == 1,
                onRepetitionsChanged: (_) {},
                onWeightChanged: (_) {},
                onComplete: () {},
              ),
          ],
          const SizedBox(height: 8),
          _UiKitSetActions(showRest: true, onRest: () {}, onAddSet: () {}),
        ],
      ),
    ),
  ),
);
