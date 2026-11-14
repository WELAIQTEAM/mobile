import 'dart:math' as math;

import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitSetRow extends StatelessWidget {
  const UiKitSetRow({
    super.key,
    required this.number,
    required this.repetitions,
    required this.weight,
    required this.target,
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
  final String target;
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
    return _SetColumns(
      height: 28,
      number: Text('$number', textAlign: TextAlign.center, style: theme.text.s14.w400.primary),
      target: Text(
        target,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.text.s14.w400.primary,
      ),
      weight: _SetNumberField(
        value: weight,
        enabled: enabled,
        label: 'Вес подхода $number',
        onChanged: onWeightChanged,
      ),
      repetitions: _SetNumberField(
        value: repetitions,
        enabled: enabled,
        label: 'Повторения подхода $number',
        onChanged: onRepetitionsChanged,
      ),
      action: UiKitIconButton(
        iconAsset: 'assets/uikit/icon_check.svg',
        label: 'Записать подход $number',
        onPressed: enabled ? onComplete : null,
        variant: UiKitIconButtonVariant.square,
        isSelected: isDone,
      ),
    );
  }
}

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

class UiKitSetAddButton extends StatelessWidget {
  const UiKitSetAddButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => _SetColumns(
    height: 28,
    number: const SizedBox.shrink(),
    target: const SizedBox.shrink(),
    weight: const SizedBox.shrink(),
    repetitions: const SizedBox.shrink(),
    action: const SizedBox.shrink(),
    trailing: UiKitButton(
      label: 'Добавить подход',
      onPressed: onPressed ?? () {},
      size: UiKitButtonSize.extraSmall,
      variant: UiKitButtonVariant.secondary,
    ),
  );
}

class _SetColumns extends StatelessWidget {
  const _SetColumns({
    required this.height,
    required this.number,
    required this.target,
    required this.weight,
    required this.repetitions,
    required this.action,
    this.trailing,
  });

  final double height;
  final Widget number;
  final Widget target;
  final Widget weight;
  final Widget repetitions;
  final Widget action;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final availableWidth = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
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
                if (trailing != null)
                  SizedBox(width: fieldWidth * 2 + 52, child: trailing)
                else ...[
                  SizedBox(width: fieldWidth, child: weight),
                  const SizedBox(width: 12),
                  SizedBox(width: fieldWidth, child: repetitions),
                  const SizedBox(width: 12),
                  SizedBox(width: 28, child: action),
                ],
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
        child: TextFormField(
          key: ValueKey('$label-$enabled'),
          initialValue: '$value',
          enabled: enabled,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: enabled ? theme.text.s12.w400.primary : theme.text.s12.w400.secondary,
          scrollPadding: const EdgeInsets.only(bottom: 100),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            filled: true,
            fillColor: theme.surface,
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
            UiKitSetRow(
              number: index + 1,
              repetitions: 12,
              weight: 20,
              target: '20 кг × 12',
              isActive: index == 1,
              isDone: index == 0,
              onRepetitionsChanged: (_) {},
              onWeightChanged: (_) {},
              onComplete: () {},
            ),
          ],
          const SizedBox(height: 8),
          const UiKitSetAddButton(),
        ],
      ),
    ),
  ),
);
