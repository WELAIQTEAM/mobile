import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxParentData, RenderFlex;
import 'package:flutter/services.dart';
import 'package:flutter/widget_previews.dart';

typedef SetValueEditor = ({String label, bool decimal, ValueChanged<num> onChanged});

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
    this.highlightCurrent = false,
    this.firstValue,
    this.wasSkipped = false,
    this.showDuration = false,
    this.durationSeconds,
    this.onEditFirst,
  }) : firstChanged = false,
       secondChanged = false,
       onEditSecond = null,
       journalEntry = false,
       isDone = false,
       isSkipped = false,
       secondValue = null;

  const UiKitSetRow.completed({
    super.key,
    required this.number,
    required this.target,
    required this.firstValue,
    required this.secondValue,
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
  Widget build(BuildContext context) => _WorkoutListSetRow(row: this);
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

class UiKitSetLog extends StatelessWidget {
  const UiKitSetLog({
    super.key,
    required this.rows,
    this.showRest = false,
    this.blurActions = true,
    this.restLabel = 'Отдых',
    this.onRest,
    required this.onAddSet,
    this.firstColumnLabel = 'KG',
    this.secondColumnLabel = 'REPS',
    this.currentRow,
    this.restEnabled = true,
  });

  final String firstColumnLabel, secondColumnLabel;
  final bool restEnabled;

  final int? currentRow;
  final List<Widget> rows;
  final bool showRest;
  final bool blurActions;
  final String restLabel;
  final VoidCallback? onRest;
  final VoidCallback? onAddSet;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _WorkoutListSetHeader(firstColumnLabel: firstColumnLabel, secondColumnLabel: secondColumnLabel),
      SizedBox(height: rows.length > 1 ? 8 : 4),
      _SetRows(currentRow: currentRow, rows: rows),
      const SizedBox(height: 12),
      _WorkoutListSetActions(
        blur: blurActions,
        showRest: showRest,
        restEnabled: restEnabled,
        restLabel: restLabel,
        onRest: onRest,
        onAddSet: onAddSet,
      ),
    ],
  );
}

// Each exercise owns its highlight. Moving within the table changes position;
// entering or leaving the table changes opacity at that exercise's row.
class _SetRows extends StatefulWidget {
  const _SetRows({required this.currentRow, required this.rows});
  final int? currentRow;
  final List<Widget> rows;

  @override
  State<_SetRows> createState() => _SetRowsState();
}

class _SetRowsState extends State<_SetRows> with SingleTickerProviderStateMixin {
  final _columnKey = GlobalKey();
  late final _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  final _position = Tween<double>(begin: 0, end: 0);
  final _opacity = Tween<double>(begin: 0, end: 0);

  @override
  void initState() {
    super.initState();
    _move();
  }

  @override
  void didUpdateWidget(_SetRows oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentRow != widget.currentRow) _move();
  }

  void _move() {
    final target = widget.currentRow;
    final progress = Curves.easeInOut.transform(_motion.value);
    final position = _position.transform(progress);
    final opacity = _opacity.transform(progress);
    final destination = target?.toDouble() ?? position;
    _position
      ..begin = _opacity.end == 0 && target != null ? destination : position
      ..end = destination;
    _opacity
      ..begin = opacity
      ..end = target == null ? 0 : 1;
    if (opacity != _opacity.end || _position.begin != destination) _motion.forward(from: 0);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SetHighlightPainter(
      _columnKey,
      _motion,
      _position,
      _opacity,
      UiKitTheme.of(context).colors.bgAccentSubtle,
      MediaQuery.disableAnimationsOf(context),
    ),
    child: Column(key: _columnKey, spacing: 4, children: widget.rows),
  );
}

class _SetHighlightPainter extends CustomPainter {
  _SetHighlightPainter(this.columnKey, this.motion, this.position, this.opacity, this.color, this.reduceMotion)
    : super(repaint: motion);
  final GlobalKey columnKey;
  final Animation<double> motion;
  final Tween<double> position, opacity;
  final Color color;
  final bool reduceMotion;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = reduceMotion ? 1.0 : Curves.easeInOut.transform(motion.value);
    final alpha = opacity.transform(progress);
    if (alpha == 0) return;
    final column = columnKey.currentContext?.findRenderObject() as RenderFlex?;
    if (column == null || column.childCount == 0) return;
    final index = position.transform(progress).clamp(0.0, (column.childCount - 1).toDouble());
    var row = column.firstChild!;
    for (var i = 0; i < index.floor(); i++) {
      row = column.childAfter(row)!;
    }
    final next = column.childAfter(row) ?? row;
    final rect = Rect.lerp(
      row.paintBounds.shift((row.parentData! as BoxParentData).offset),
      next.paintBounds.shift((next.parentData! as BoxParentData).offset),
      index - index.floor(),
    )!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(12)),
      Paint()..color = color.withValues(alpha: color.a * alpha),
    );
  }

  @override
  bool shouldRepaint(_SetHighlightPainter oldDelegate) =>
      color != oldDelegate.color || reduceMotion != oldDelegate.reduceMotion;
}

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
          color: enabled && focused && !row.highlightCurrent ? theme.colors.bgAccentSubtle : theme.transparent,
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
      return Expanded(
        child: UiKitGradientSurface(blur: blur, boundedBlur: blur, child: content),
      );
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

class _SetNumberField extends StatelessWidget {
  const _SetNumberField({
    required this.value,
    required this.enabled,
    required this.label,
    required this.onChanged,
    this.showEmptyAsDash = false,
  });

  final bool showEmptyAsDash;
  final int value;
  final bool enabled;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final showDash = showEmptyAsDash && value == 0;
    return Focus(
      canRequestFocus: false,
      child: Builder(
        builder: (context) {
          final highlighted = Focus.of(context).hasFocus;
          return SizedBox(
            height: 36,
            child: Semantics(
              label: label,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: highlighted ? theme.colors.bgAccentSubtle : theme.colors.bgControl,
                  border: Border.all(
                    color: highlighted ? theme.colors.borderAccent : theme.colors.borderMain,
                    width: highlighted ? 1.5 : 1,
                  ),
                  borderRadius: BorderRadius.circular(12),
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
                    style: highlighted ? theme.type.body.main : theme.type.body.secondary,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      hintText: showDash ? '—' : null,
                      hintStyle: showDash ? theme.type.body.secondary : null,
                      contentPadding: EdgeInsets.only(left: !highlighted ? 7 : 4, right: 4),
                      filled: false,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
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
Widget uiKitSetRowPreview() => SizedBox(
  width: 350,
  child: UiKitSetLog(
    rows: const [
      UiKitSetRow.completed(number: 1, target: '20 kg × 12', firstValue: '20', secondValue: '12'),
      UiKitSetRow.skipped(number: 2, target: '20 kg × 12'),
    ],
    onAddSet: () {},
  ),
);
