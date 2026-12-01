import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
typedef SetValueEditor = ({String label, bool decimal, ValueChanged<num> onChanged});

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSetRow extends StatelessWidget {
  const UiKitSetRow({
    super.key,
    required this.number,
    required int this.repetitions,
    required int this.weight,
    required this.target,
    required this.isActive,
    required ValueChanged<int> this.onRepetitionsChanged,
    required ValueChanged<int> this.onWeightChanged,
    required this.onComplete,
    this.isBusy = false,
    this.isLogging = false,
    this.listStyle = false,
    this.highlightCurrent = false,
    this.firstValue,
    this.wasSkipped = false,
    this.showDuration = false,
    this.durationSeconds,
    this.firstChanged = false,
    this.secondChanged = false,
    this.onEditFirst,
    this.onEditSecond,
  }) : journalEntry = false,
       isDone = false,
       isSkipped = false,
       secondValue = null;

  const UiKitSetRow.completed({
    super.key,
    required this.number,
    required this.target,
    required this.firstValue,
    required this.secondValue,
    this.listStyle = false,
    this.journalEntry = false,
    this.firstChanged = false,
    this.secondChanged = false,
    this.onEditFirst,
    this.onEditSecond,
    this.onComplete,
  }) : highlightCurrent = false,
       showDuration = false,
       durationSeconds = null,
       wasSkipped = false,
       isDone = true,
       isSkipped = false,
       repetitions = null,
       weight = null,
       isActive = false,
       isBusy = false,
       isLogging = false,
       onRepetitionsChanged = null,
       onWeightChanged = null;

  const UiKitSetRow.skipped({
    super.key,
    required this.number,
    required this.target,
    this.firstValue,
    this.secondValue,
    this.listStyle = false,
    this.journalEntry = false,
    this.firstChanged = false,
    this.secondChanged = false,
    this.onEditFirst,
    this.onEditSecond,
    this.onComplete,
  }) : highlightCurrent = false,
       showDuration = false,
       durationSeconds = null,
       wasSkipped = false,
       isDone = false,
       isSkipped = true,
       repetitions = null,
       weight = null,
       isActive = false,
       isBusy = false,
       isLogging = false,
       onRepetitionsChanged = null,
       onWeightChanged = null;

  final bool highlightCurrent;
  final bool journalEntry;
  final bool firstChanged, secondChanged;
  final SetValueEditor? onEditFirst, onEditSecond;
  final bool listStyle;
  final bool wasSkipped;
  final bool showDuration;
  final int? durationSeconds;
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
  final bool isLogging;
  final ValueChanged<int>? onRepetitionsChanged;
  final ValueChanged<int>? onWeightChanged;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final enabled = isActive && !isBusy;
    if (listStyle) return _WorkoutListSetRow(row: this);
    Widget completedValue(String? text) => Opacity(
      opacity: text == null ? 0.2 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(color: theme.colors.bgControl, borderRadius: BorderRadius.circular(8)),
        child: Center(
          child: Text(text ?? '—', style: theme.type.body.success, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
    Widget skippedValue(String? text) => DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.bgSecondary,
        border: Border.all(color: theme.colors.textError),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          text ?? '—',
          style: theme.type.body.secondary,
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
          style: isSkipped ? theme.type.bodySmall.secondary : theme.type.bodySmall.main,
        ),
        target: Text(
          target,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: isSkipped ? theme.type.bodySmall.secondary : theme.type.bodySmall.main,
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
                  decoration: BoxDecoration(color: theme.colors.bgSecondary, borderRadius: BorderRadius.circular(8)),
                  child: Center(
                    child: SvgPicture.asset(
                      Assets.uikit.iconSkippedSet.path,
                      colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              )
            : isDone
            ? SizedBox.square(
                dimension: 28,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: theme.colors.bgControl, borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.check, size: 20, color: theme.colors.textSuccess),
                ),
              )
            : UiKitIconButton(
                iconAsset: Assets.uikit.iconCheck.path,
                label: isLogging ? 'Сохранение подхода $number' : 'Записать подход $number',
                onPressed: enabled && !isLogging ? onComplete : null,
                loading: isLogging,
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSetRowHeader extends StatelessWidget {
  const UiKitSetRowHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = UiKitTheme.of(context).type.caption.secondary;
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSetLog extends StatelessWidget {
  const UiKitSetLog({
    super.key,
    required this.rows,
    this.showRest = false,
    this.blurActions = true,
    this.restLabel = 'Отдых',
    this.onRest,
    required this.onAddSet,
    this.listStyle = false,
    this.firstColumnLabel = 'KG',
    this.secondColumnLabel = 'REPS',
    this.restEnabled = true,
  });

  final String firstColumnLabel, secondColumnLabel;
  final bool restEnabled;
  final bool listStyle;
  final List<Widget> rows;
  final bool showRest;
  final bool blurActions;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback? onAddSet;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (listStyle)
        _WorkoutListSetHeader(firstColumnLabel: firstColumnLabel, secondColumnLabel: secondColumnLabel)
      else
        const UiKitSetRowHeader(),
      SizedBox(height: listStyle && rows.length > 1 ? 8 : 4),
      if (listStyle) Column(spacing: 4, children: rows) else Column(spacing: 8, children: rows),
      SizedBox(height: listStyle ? 12 : 8),
      if (listStyle)
        _WorkoutListSetActions(
          blur: blurActions,          showRest: showRest,
          restEnabled: restEnabled,
          restLabel: restLabel,
          onRest: onRest,
          onAddSet: onAddSet,
        )
      else
        _UiKitSetActions(showRest: showRest, restLabel: restLabel, onRest: onRest, onAddSet: onAddSet),
    ],
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _UiKitSetActions extends StatelessWidget {
  const _UiKitSetActions({this.showRest = false, this.restLabel = 'Отдых', this.onRest, required this.onAddSet});

  final bool showRest;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback? onAddSet;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    Widget button({required Widget child, required VoidCallback? onTap, required double minWidth}) => ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: 32),
      child: Material(
        color: theme.colors.bgAccentSubtle,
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
                        SvgPicture.asset(
                          Assets.uikit.iconRest.path,
                          colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                        ),
                        const SizedBox(width: 4),
                        Text(restLabel, style: theme.type.caption.accent),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                button(
                  minWidth: 112,
                  onTap: onAddSet,
                  child: Text('Добавить подход', textAlign: TextAlign.center, style: theme.type.caption.accent),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _WorkoutListColumns extends StatelessWidget {
  const _WorkoutListColumns({
    this.header = false,
    required this.number,
    required this.target,
    required this.first,
    required this.second,
    required this.action,
  });
  final bool header;
  final Widget number;
  final Widget target;
  final Widget first;
  final Widget second;
  final Widget action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.max(constraints.maxWidth, 290.0);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: width == constraints.maxWidth ? const NeverScrollableScrollPhysics() : null,
        clipBehavior: width == constraints.maxWidth ? Clip.none : Clip.hardEdge,
        child: SizedBox(
          width: width,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: header ? 4 : 0),
            child: Row(
              children: [
                SizedBox(width: header ? 22 : 20, child: number),
                const SizedBox(width: 8),
                Expanded(child: target),
                const SizedBox(width: 8),
                SizedBox(width: 70, child: first),
                const SizedBox(width: 8),
                SizedBox(width: 58, child: second),
                const SizedBox(width: 8),
                SizedBox(width: 36, child: action),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _WorkoutListSetHeader extends StatelessWidget {
  const _WorkoutListSetHeader({required this.firstColumnLabel, required this.secondColumnLabel});
  final String firstColumnLabel, secondColumnLabel;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final style = theme.type.overline.secondary;
    return _WorkoutListColumns(
      header: true,
      number: Text('SET', softWrap: false, overflow: TextOverflow.visible, style: style),
      target: Text('TARGET', style: style),
      first: Text(firstColumnLabel.toUpperCase(), textAlign: TextAlign.center, style: style),
      second: Text(secondColumnLabel, textAlign: TextAlign.center, style: style),
      action: const SizedBox.shrink(),
    );
  }
}

class _WorkoutListSetRow extends StatefulWidget {
  const _WorkoutListSetRow({required this.row});
  final UiKitSetRow row;

  @override
  State<_WorkoutListSetRow> createState() => _WorkoutListSetRowState();
}

class _WorkoutListSetRowState extends State<_WorkoutListSetRow> {
  bool focused = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final theme = UiKitTheme.of(context);
    final skipped = row.isSkipped || row.wasSkipped;
    final enabled = row.isActive && !row.isBusy;
    final locked = !row.isActive && !row.isDone && !row.isSkipped;
    final canLog = enabled && !row.isLogging;
    final editing = enabled && (focused || row.highlightCurrent);
    Widget value(String? text, [SetValueEditor? editor, bool changed = false]) {
      final style = skipped || locked
          ? theme.type.body.secondary.copyWith(color: theme.colors.textSecondary.withValues(alpha: locked ? .5 : .75))
          : row.isDone || changed
          ? theme.type.body.main
          : theme.type.body.secondary;
      final radius = BorderRadius.circular(12);
      return SizedBox(
        height: 36,
        child: CustomPaint(
          foregroundPainter: skipped && !changed ? _DashedSetBorder(theme.colors.borderStrong) : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: changed
                  ? theme.colors.bgAccentSubtle
                  : skipped
                  ? null
                  : theme.colors.bgControl,
              border: skipped && !changed
                  ? null
                  : Border.all(color: changed ? theme.colors.borderAccent : theme.colors.borderMain),
              borderRadius: radius,
            ),
            child: editor == null
                ? Center(
                    child: Text(text ?? '—', maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                  )
                : _InlineSetValue(text: text ?? '', editor: editor, style: style),
          ),
        ),
      );
    }

    return Focus(
      canRequestFocus: false,
      onFocusChange: (value) => setState(() => focused = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: editing ? theme.colors.bgAccentSubtle : theme.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: _WorkoutListColumns(
          number: Text(
            '${row.number}',
            textAlign: TextAlign.center,
            style: editing ? theme.type.body.accent : theme.type.body.secondary,
          ),
          target: Text(
            skipped ? 'Skipped' : row.target,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.type.caption.secondary,
          ),
          first: locked
              ? value(null)
              : row.isDone || row.isSkipped
              ? value(row.firstValue, row.onEditFirst, row.firstChanged)
              : row.firstValue != null
              ? value(row.firstValue, row.onEditFirst)
              : row.showDuration
              ? value(row.durationSeconds?.toString())
              : _SetNumberField(
                  value: row.weight!,
                  enabled: enabled,
                  label: 'Вес подхода ${row.number}',
                  onChanged: row.onWeightChanged!,
                  listStyle: true,
                  showEmptyAsDash: true,
                ),
          second: locked
              ? value(null)
              : row.isDone || row.isSkipped
              ? value(row.secondValue, row.onEditSecond, row.secondChanged)
              : _SetNumberField(
                  value: row.repetitions!,
                  enabled: enabled,
                  label: 'Повторения подхода ${row.number}',
                  onChanged: row.onRepetitionsChanged!,
                  listStyle: true,
                ),
          action: Container(
            height: 36,
            decoration: BoxDecoration(
              color: row.isDone ? theme.colors.bgAccent : theme.colors.bgControl,
              boxShadow: row.isDone ? [theme.compactAccentGlow] : null,
              borderRadius: BorderRadius.circular(12),
              border: row.isDone
                  ? null
                  : Border.all(
                      color: enabled || skipped ? theme.colors.borderStrong : theme.colors.borderMain,
                      width: 1.5,
                    ),
            ),
            child: Material(
              color: theme.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: canLog || row.isDone || row.isSkipped ? row.onComplete : null,
                child: Semantics(
                  button: row.onComplete != null,
                  enabled: row.onComplete != null && (canLog || row.isDone || row.isSkipped),
                  label: row.isLogging
                      ? 'Saving set ${row.number}'
                      : row.isDone
                      ? 'Set ${row.number} completed'
                      : skipped
                      ? 'Set ${row.number} skipped'
                      : locked
                      ? 'Set ${row.number} locked'
                      : 'Log set ${row.number}',
                  child: Center(
                    child: row.isLogging
                        ? CupertinoActivityIndicator(radius: 8, color: theme.colors.textAccent)
                        : row.isDone
                        ? Assets.uikit.iconActiveCheck.svg(
                            width: 16,
                            height: 16,
                            colorFilter: ColorFilter.mode(theme.colors.textOnAccent, BlendMode.srcIn),
                          )
                        : skipped
                        ? Assets.uikit.iconActiveSkip.svg(
                            colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                            width: 16,
                            height: 16,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _InlineSetValue extends StatefulWidget {
  const _InlineSetValue({required this.text, required this.editor, required this.style});
  final String text;
  final SetValueEditor editor;
  final TextStyle style;
  @override
  State<_InlineSetValue> createState() => _InlineSetValueState();
}

class _InlineSetValueState extends State<_InlineSetValue> {
  late final _controller = TextEditingController(text: widget.text);
  late final _focus = FocusNode()..addListener(_syncDisplay);
  void _syncDisplay() {
    if (!_focus.hasFocus && _controller.text != widget.text) _controller.text = widget.text;
  }

  @override
  void didUpdateWidget(_InlineSetValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncDisplay();
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editor = widget.editor;
    final pattern = editor.decimal ? RegExp(r'^\d*(?:[.,]\d*)?$') : RegExp(r'^\d*$');
    return Semantics(
      label: editor.label,
      child: Center(
        // RenderEditable reserves 2 px for the caret and a 1 px gap on the right.
        child: Padding(
          padding: const EdgeInsets.only(left: 3),
          child: TextField(
            controller: _controller,
            cursorWidth: 2,
            focusNode: _focus,
            selectAllOnFocus: true,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            style: widget.style,
            keyboardType: TextInputType.numberWithOptions(decimal: editor.decimal),
            textInputAction: TextInputAction.done,
            scrollPadding: const EdgeInsets.only(bottom: 100),
            decoration: InputDecoration(
              isCollapsed: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: '—',
              hintStyle: widget.style,
            ),
            inputFormatters: [TextInputFormatter.withFunction((old, next) => pattern.hasMatch(next.text) ? next : old)],
            onTapOutside: (_) => _focus.unfocus(),
            onChanged: (text) {
              final number = num.tryParse(text.replaceAll(',', '.'));
              if (number != null && number.isFinite) editor.onChanged(number);
            },
          ),
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _DashedSetBorder extends CustomPainter {
  const _DashedSetBorder(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(.5);
    final path = Path()..addRRect(RRect.fromRectAndRadius(bounds, const Radius.circular(11.5)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var offset = 0.0; offset < metric.length; offset += 6) {
        canvas.drawPath(metric.extractPath(offset, math.min(offset + 3, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSetBorder oldDelegate) => oldDelegate.color != color;
}

class _WorkoutListSetActions extends StatelessWidget {
  const _WorkoutListSetActions({
    required this.showRest,
    required this.blur,
    required this.restEnabled,
    required this.restLabel,
    required this.onRest,
    required this.onAddSet,
  });
  final bool showRest;
  final bool blur;
  final bool restEnabled;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback? onAddSet;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    Widget button({required String label, required Widget icon, required VoidCallback? onTap, bool subdued = false}) {
      final content = Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 34,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: subdued ? theme.type.caption.secondary : theme.type.caption.main,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return Expanded(child: UiKitGradientSurface(blur: blur, boundedBlur: blur, child: content));
    }

    return Row(
      children: [
        if (showRest) ...[
          button(
            label: restLabel,
            icon: Assets.uikit.iconActiveRest.svg(
              width: 14,
              height: 14,
              colorFilter: ColorFilter.mode(
                restEnabled ? theme.colors.textMain : theme.colors.textSecondary,
                BlendMode.srcIn,
              ),
            ),
            onTap: onRest,
            subdued: !restEnabled,
          ),
          const SizedBox(width: 8),
        ],
        button(
          label: 'Add set',
          icon: Assets.uikit.iconActiveAddSet.svg(
            width: 14,
            height: 14,
            colorFilter: ColorFilter.mode(
              onAddSet == null ? theme.colors.textSecondary : theme.colors.textMain,
              BlendMode.srcIn,
            ),
          ),
          onTap: onAddSet,
          subdued: onAddSet == null,
        ),
      ],
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _SetNumberField extends StatelessWidget {
  const _SetNumberField({
    required this.value,
    required this.enabled,
    required this.label,
    required this.onChanged,
    this.listStyle = false,
    this.showEmptyAsDash = false,
  });
  final bool listStyle;

  final bool showEmptyAsDash;
  final int value;
  final bool enabled;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final showDash = listStyle && showEmptyAsDash && value == 0;
    return Focus(
      canRequestFocus: false,
      child: Builder(
        builder: (context) {
          final highlighted = listStyle && Focus.of(context).hasFocus;
          return SizedBox(
            height: listStyle ? 36 : 28,
            child: Semantics(
              label: label,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: listStyle
                      ? (highlighted ? theme.colors.bgAccentSubtle : theme.colors.bgControl)
                      : theme.colors.bgSecondary,
                  border: listStyle
                      ? Border.all(
                          color: highlighted ? theme.colors.borderAccent : theme.colors.borderMain,
                          width: highlighted ? 1.5 : 1,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(listStyle ? 12 : 8),
                ),
                child: TextSelectionTheme(
                  data: TextSelectionTheme.of(context).copyWith(
                    cursorColor: theme.colors.textAccent,
                    selectionHandleColor: theme.colors.textAccent,
                    selectionColor: theme.colors.bgAccentSubtle,
                  ),
                  child: TextFormField(
                    key: ValueKey('$label-$enabled'),
                    initialValue: showDash ? '' : '$value',
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    expands: true,
                    maxLines: null,
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    style: listStyle
                        ? (highlighted ? theme.type.body.main : theme.type.body.secondary)
                        : (enabled ? theme.type.body.main : theme.type.body.secondary),
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      hintText: showDash ? '—' : null,
                      hintStyle: showDash ? theme.type.body.secondary : null,
                      contentPadding: EdgeInsets.only(left: listStyle && !highlighted ? 7 : 4, right: 4),
                      filled: false,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: listStyle ? BorderSide.none : BorderSide(color: theme.colors.borderAccent),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (text) {
                      final number = int.tryParse(text);
                      if (number != null) onChanged(number);
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

@Preview(name: 'Workout set rows')
Widget uiKitSetRowPreview() => Builder(
  builder: (context) => Material(
    color: UiKitTheme.of(context).colors.bgSecondary,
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
