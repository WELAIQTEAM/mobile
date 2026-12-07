import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widget_previews.dart';

/// The Onest font does not contain the two trend arrows.
TextSpan uiKitChartChangeSpan(String label, TextStyle style) {
  final up = label.startsWith('▲ ');
  if (!up && !label.startsWith('▼ ')) return TextSpan(text: label, style: style);
  final size = style.fontSize!;
  return TextSpan(
    style: style,
    children: [
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: RotatedBox(
          quarterTurns: up ? 3 : 1,
          child: Assets.uikit.playTriangle.svg(
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(style.color!, BlendMode.srcIn),
          ),
        ),
      ),
      TextSpan(text: label.substring(1), semanticsLabel: label),
    ],
  );
}

typedef UiKitBarSegment = ({double value, String label});

@immutable
class UiKitBarPoint {
  const UiKitBarPoint({
    required this.label,
    required this.date,
    required this.value,
    required this.valueLabel,
    this.changeLabel,
    this.future = false,
    this.segments = const [],
  });

  final String label, date, valueLabel;
  final double? value;
  final String? changeLabel;
  final bool future;

  /// Oldest workout first. Each label includes its formatted contribution.
  final List<UiKitBarSegment> segments;
}

class UiKitBarChart extends StatefulWidget {
  const UiKitBarChart({
    super.key,
    required this.points,
    this.weightScale = false,
    this.sessionLayout = false,
    this.paginationEnabled = false,
    this.onLoadOlder,
    this.totalCount,
    this.historyMinimum,
    this.historyMaximum,
  });

  /// Chronological order. Null values represent missing days.
  final List<UiKitBarPoint> points;
  final bool weightScale, paginationEnabled;
  final bool sessionLayout;

  /// Pass null when history is exhausted. Complete after the page is applied.
  final Future<void> Function()? onLoadOlder;
  final int? totalCount;

  /// Global extrema for a partially loaded history, excluding missing values.
  final double? historyMinimum, historyMaximum;

  @override
  State<UiKitBarChart> createState() => _UiKitBarChartState();
}

class _UiKitBarChartState extends State<UiKitBarChart> {
  final _scroll = ScrollController(keepScrollOffset: false);
  // Distance from the newest point stays stable when older points are prepended.
  int? _hintFromEnd;
  bool _loading = false;
  int _pageFromEnd = 0;
  bool _atOldest = false;
  ScrollPosition? _parentScroll;
  late int _latest;
  late int _breakdownRows;
  late double _minimum, _maximum;

  void _updateScale() {
    final points = widget.points;
    // Reserve space before selection. Longer workout lists scroll inside the hint.
    _breakdownRows = points.any((p) => !p.future && p.value != null && p.segments.length > 1) ? 2 : 0;
    _latest = points.lastIndexWhere((p) => p.value != null && !p.future);
    _maximum = widget.historyMaximum ?? points.fold<double>(0, (v, p) => math.max(v, p.value ?? 0));
    final positive = points.map((p) => p.value ?? 0.0).where((v) => v > 0);
    _minimum = widget.weightScale ? (widget.historyMinimum ?? positive.fold<double>(_maximum, math.min)) * .9 : 0.0;
  }

  @override
  void initState() {
    super.initState();
    _updateScale();
  }

  @override
  void didUpdateWidget(UiKitBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.points != oldWidget.points ||
        widget.historyMinimum != oldWidget.historyMinimum ||
        widget.historyMaximum != oldWidget.historyMaximum ||
        widget.weightScale != oldWidget.weightScale) {
      _updateScale();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (position == _parentScroll) return;
    _parentScroll?.isScrollingNotifier.removeListener(_parentScrolled);
    _parentScroll = position;
    position?.isScrollingNotifier.addListener(_parentScrolled);
  }

  void _parentScrolled() {
    if (_parentScroll?.isScrollingNotifier.value == true) _dismiss();
  }

  void _dismiss() {
    if (_hintFromEnd != null) setState(() => _hintFromEnd = null);
  }

  Future<void> _loadOlder() async {
    final load = widget.onLoadOlder;
    if (!widget.paginationEnabled || load == null || _loading) return;
    _loading = true;
    try {
      await load();
    } finally {
      _loading = false;
    }
  }

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification is ScrollStartNotification) _dismiss();
    if (notification is ScrollUpdateNotification || notification is OverscrollNotification) {
      final olderPages = (widget.points.length / 12).ceil() - 1;
      final page = metrics.maxScrollExtent > 0
          ? (metrics.pixels.clamp(0.0, metrics.maxScrollExtent) / metrics.maxScrollExtent * olderPages).round()
          : 0;
      final atOldest = metrics.extentAfter < 0.5;
      if (page != _pageFromEnd || atOldest != _atOldest) {
        setState(() {
          _pageFromEnd = page;
          _atOldest = atOldest;
        });
      }
      final delta = notification is ScrollUpdateNotification
          ? notification.scrollDelta ?? 0
          : (notification as OverscrollNotification).overscroll;
      if (delta > 0 && metrics.extentAfter < metrics.viewportDimension / 3) _loadOlder();
    }
    return false;
  }

  @override
  void dispose() {
    _parentScroll?.isScrollingNotifier.removeListener(_parentScrolled);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final points = widget.points;
    final count = points.length;
    final slots = math.max(widget.sessionLayout ? 1 : 7, count);
    final visible = math.min(slots, 12);
    final plotHeight = widget.sessionLayout ? 88.0 : 96.0;
    final total = math.max(count, widget.totalCount ?? 0);
    final pages = (total / 12).ceil();
    final latest = _latest;
    final selected = _hintFromEnd == null ? latest : count - 1 - _hintFromEnd!;
    final hint = _hintFromEnd != null && selected >= 0 && selected < count ? points[selected] : null;
    double height(UiKitBarPoint? p) {
      final value = p?.value ?? 0;
      if (value <= 0 || _maximum <= _minimum) return 4;
      if (widget.sessionLayout && widget.weightScale && widget.historyMinimum != null) {
        final minimum = widget.historyMinimum!;
        if (_maximum == minimum) return plotHeight;
        return (40 + (plotHeight - 40) * (value - minimum) / (_maximum - minimum)).clamp(1, plotHeight).toDouble();
      }
      return (plotHeight * (value - _minimum) / (_maximum - _minimum)).clamp(1, plotHeight).toDouble();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cell = width / visible;
        final barWidth = math.min(cell, 32.0 - math.max(0, visible - 7) * 3.2);
        final offset = _scroll.hasClients ? _scroll.offset : 0.0;
        final spread = widget.sessionLayout && count > 1 && count <= 12;
        double shift(int index) => spread ? (index / (count - 1) - .5) * (cell - barWidth) : 0;
        final center = (selected + .5 - (slots - visible)) * cell + offset + shift(selected);
        final scale = MediaQuery.textScalerOf(context);
        final labelHeight = scale.scale(12) * 2.5;
        final hintHeight =
            18 +
            (scale.scale(11) * 1.25).ceilToDouble() +
            (_breakdownRows == 0 ? 2 : 8) +
            scale.scale(20) * 1.2 +
            scale.scale(12) * 1.25 * _breakdownRows;
        final hintAreaHeight = 16 + hintHeight.ceilToDouble();
        final canLoad = widget.paginationEnabled && widget.onLoadOlder != null;
        return TapRegion(
          onTapOutside: (_) => _dismiss(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: hintAreaHeight,
                child: hint == null
                    ? null
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          Positioned(
                            left: center - .75,
                            top: 0,
                            bottom: 0,
                            width: 1.5,
                            child: ColoredBox(color: theme.colors.borderAccent),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _HintPosition(
                              center: center,
                              child: _Hint(key: ValueKey(selected), point: hint, last: selected == latest),
                            ),
                          ),
                        ],
                      ),
              ),
              SizedBox(
                height: plotHeight + 8 + labelHeight,
                child: Stack(
                  children: [
                    if (hint != null)
                      Positioned(
                        left: center - .75,
                        top: 0,
                        width: 1.5,
                        height: plotHeight - height(hint),
                        child: ColoredBox(color: theme.colors.borderAccent),
                      ),
                    NotificationListener<ScrollNotification>(
                      key: const ValueKey('chart-scroll'),
                      onNotification: _onScroll,
                      child: ListView.builder(
                        controller: _scroll,
                        addRepaintBoundaries: false,
                        reverse: true,
                        scrollDirection: Axis.horizontal,
                        physics: canLoad
                            ? const AlwaysScrollableScrollPhysics()
                            : count <= 12
                            ? const NeverScrollableScrollPhysics()
                            : null,
                        padding: EdgeInsets.zero,
                        itemExtent: cell,
                        itemCount: slots,
                        itemBuilder: (context, reverseIndex) {
                          final index = slots - 1 - reverseIndex;
                          final point = index < count ? points[index] : null;
                          final active = index == selected && point?.value != null;
                          final last = index == latest && !active;
                          final tap = point?.value != null && !point!.future
                              ? () => setState(() => _hintFromEnd = count - 1 - index)
                              : null;
                          return _BarColumn(
                            alignment: Alignment(spread ? 2 * index / (count - 1) - 1 : 0, 1),
                            point: point,
                            active: active,
                            last: last,
                            tap: tap,
                            dismiss: _dismiss,
                            barWidth: barWidth,
                            barHeight: height(point),
                            labelHeight: labelHeight,
                          );
                        },
                      ),
                    ),
                    if (count > 12 && offset < (count - visible) * cell - .5)
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 32,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                // The first 16 px of the 48 px fade lie in the card padding.
                                colors: [
                                  theme.colors.bgSecondary.withValues(alpha: .86),
                                  theme.colors.bgSecondary.withValues(alpha: .85),
                                  theme.colors.bgSecondary.withValues(alpha: 0),
                                ],
                                stops: const [0, .025, 1],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (pages > 1) ...[
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (_, box) {
                    final current = (pages - 1 - _pageFromEnd).clamp(0, pages - 1);
                    final markers = math.min(pages, math.max(1, ((box.maxWidth - 10) / 10).floor()));
                    final start = (current - markers ~/ 2).clamp(0, pages - markers);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        for (var i = start; i < start + markers; i++)
                          Container(
                            width: i == current ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == current ? theme.colors.bgAccent : theme.colors.bgControl,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
              if (total == 1 || total == 2) ...[
                const SizedBox(height: 12),
                Text('Trend appears after 3 sessions.', style: theme.type.caption.secondary),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.alignment,
    required this.point,
    required this.active,
    required this.last,
    required this.tap,
    required this.dismiss,
    required this.barWidth,
    required this.barHeight,
    required this.labelHeight,
  });
  final Alignment alignment;
  final UiKitBarPoint? point;
  final bool active, last;
  final VoidCallback? tap;
  final VoidCallback dismiss;
  final double barWidth, barHeight, labelHeight;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final point = this.point;
    final label = point?.label ?? '';
    final newLine = label.indexOf('\n');
    return Semantics(
      label: point == null ? null : '${point.date}, ${point.valueLabel}',
      selected: active,
      excludeSemantics: true,
      onTap: tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap ?? dismiss,
        child: Align(
          alignment: alignment,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                width: barWidth,
                height: barHeight,
                child: _Bar(
                  segments: point?.segments ?? const [],
                  active: active,
                  last: last,
                  dimmed: point == null || point.future,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: labelHeight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      text: active && newLine >= 0 ? label.substring(0, newLine) : label,
                      style: active
                          ? theme.type.caption.main
                          : last
                          ? theme.type.caption.accent
                          : theme.type.caption.secondary,
                      children: [
                        if (active && newLine >= 0)
                          TextSpan(text: label.substring(newLine), style: theme.type.caption.secondary),
                      ],
                    ),
                    textAlign: TextAlign.center,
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

class _Bar extends StatelessWidget {
  const _Bar({required this.segments, required this.active, required this.last, required this.dimmed});
  final List<UiKitBarSegment> segments;
  final bool active, last, dimmed;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final color = active ? colors.bgAccent : colors.bgControl;
    final fill = dimmed ? color.withValues(alpha: color.a * .5) : color;
    final positive = segments.where((s) => s.value > 0).toList();
    final radius = BorderRadius.circular(8);
    if (positive.length < 2) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: radius,
          border: last ? Border.all(color: colors.borderAccent, width: 1.5) : null,
        ),
      );
    }
    return ClipRRect(
      borderRadius: radius,
      child: LayoutBuilder(
        builder: (_, box) {
          final total = positive.fold<double>(0, (sum, s) => sum + s.value);
          final gap = math.min(2.0, box.maxHeight / (2 * positive.length));
          final available = box.maxHeight - gap * (positive.length - 1);
          return Column(
            verticalDirection: VerticalDirection.up,
            spacing: gap,
            children: [
              for (final s in positive)
                Container(
                  height: available * s.value / total,
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(2),
                    border: last ? Border.all(color: colors.borderAccent, width: 1.5) : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({super.key, required this.point, required this.last});
  final UiKitBarPoint point;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final multi = point.segments.length > 1;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(t.colors.bgAccentSubtle, t.colors.bgSecondary),
        border: Border.all(color: t.colors.borderAccent),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        child: SingleChildScrollView(
          primary: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  point.date,
                  if (multi) '${point.segments.length} workouts',
                  if (last) 'Last',
                ].join(' · ').toUpperCase(),
                style: t.type.overline.accent,
              ),
              SizedBox(height: multi ? 4 : 2),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(point.valueLabel.toUpperCase(), style: t.type.h4.main),
                  if (point.changeLabel != null)
                    Text.rich(uiKitChartChangeSpan(point.changeLabel!, t.type.caption.accent)),
                ],
              ),
              if (multi) const SizedBox(height: 4),
              if (multi)
                for (final s in point.segments) Text(s.label, style: t.type.caption.secondary),
            ],
          ),
        ),
      ),
    );
  }
}

// Position the measured tooltip without estimating text widths or clipping large fonts.
class _HintPosition extends SingleChildRenderObjectWidget {
  const _HintPosition({required this.center, required super.child});
  final double center;
  @override
  _HintBox createRenderObject(BuildContext context) => _HintBox(center);
  @override
  void updateRenderObject(BuildContext context, _HintBox renderObject) => renderObject.center = center;
}

class _HintBox extends RenderPositionedBox {
  _HintBox(this._center) : super(heightFactor: 1, alignment: Alignment.topLeft);
  double _center;
  set center(double value) {
    if (_center == value) return;
    _center = value;
    markNeedsLayout();
  }

  @override
  void alignChild() {
    final data = child!.parentData! as BoxParentData;
    final space = size.width - child!.size.width;
    data.offset = Offset((_center - child!.size.width / 2).clamp(0.0, math.max(0.0, space)).toDouble(), 0);
  }
}

@Preview(name: 'Session history · scroll and tap')
Widget barChartPreview() => Material(
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: UiKitBarChart(
      weightScale: true,
      points: [
        for (var i = 1; i <= 20; i++)
          UiKitBarPoint(
            label: '$i\nOct',
            date: 'Oct $i',
            value: 50.0 + i,
            valueLabel: '${50 + i} kg',
            changeLabel: i == 1 ? null : '▲ 1 kg',
          ),
      ],
    ),
  ),
);
