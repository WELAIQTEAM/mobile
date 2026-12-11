import 'dart:math' as math;

import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeProgramPhases extends StatelessWidget {
  const HomeProgramPhases({super.key, required this.program, this.horizontalInset = 0, this.showDividers = false});
  final TrainingProgram program;
  final double horizontalInset;
  final bool showDividers;

  static const _gap = 8.0;
  static const _dividerInset = 9.0;
  static const _maxWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    final phases = program.phases;
    if (phases.isEmpty) return const SizedBox.shrink();
    final type = UiKitTheme.of(context).type;
    final label = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    final widths = <double>[];
    for (final phase in phases) {
      label.text = TextSpan(text: phase.title.toUpperCase(), style: type.h4.main);
      label.layout();
      final track = phase.durationWeeks * 21.0 + (phase.durationWeeks - 1) * 4;
      widths.add(math.max(track, label.width.ceilToDouble()).clamp(96.0, _maxWidth).toDouble());
    }
    label.dispose();
    return LayoutBuilder(
      builder: (context, bounds) {
        final viewport = bounds.maxWidth;
        if (viewport <= 0) return const SizedBox.shrink();
        final contentWidth = viewport - 2 * horizontalInset;
        if (contentWidth <= 0) return const SizedBox.shrink();
        final separation = _gap + (showDividers ? _dividerInset : 0);
        final available = contentWidth - (phases.length - 1) * separation;
        final total = widths.fold(0.0, (sum, width) => sum + width);
        final overflow = phases.length > 1 && total > available;
        final fitted = [...widths];
        if (phases.length == 1) {
          fitted[0] = contentWidth;
        } else if (!overflow) {
          // Reserve the wide phases first, then share the rest equally.
          var remaining = available;
          var count = phases.length;
          for (final width in widths.toList()..sort((a, b) => b.compareTo(a))) {
            if (count == 1 || width <= remaining / count) break;
            remaining -= width;
            count--;
          }
          final share = math.min(_maxWidth, remaining / count);
          for (var i = 0; i < fitted.length; i++) {
            fitted[i] = math.max(widths[i], share);
          }
        }
        var firstWeek = 1;
        var left = horizontalInset;
        var initialOffset = 0.0;
        final blocks = <Widget>[];
        for (final (i, phase) in phases.indexed) {
          final active = i + 1 == program.displayPhase;
          if (active) initialOffset = math.max(0, left + fitted[i] - viewport);
          final block = SizedBox(
            width: fitted[i],
            child: _PhaseBlock(
              phase: phase,
              number: i + 1,
              active: active,
              firstWeek: firstWeek,
              currentWeek: program.displayWeek,
            ),
          );
          blocks.add(
            i == 0 || !showDividers
                ? block
                : Container(
                    padding: const EdgeInsets.only(left: _dividerInset - 1),
                    decoration: BoxDecoration(
                      border: Border(left: BorderSide(color: UiKitTheme.of(context).colors.borderMain)),
                    ),
                    child: block,
                  ),
          );
          firstWeek += phase.durationWeeks;
          left += fitted[i] + separation;
        }
        final row = Row(
          mainAxisAlignment: overflow ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _gap,
          children: blocks,
        );
        final paddedRow = Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalInset),
          child: row,
        );
        if (!overflow) return paddedRow;
        final extent = total - available;
        return _ScrollablePhases(
          key: ValueKey((program.id, program.displayPhase, viewport, extent, initialOffset)),
          initialOffset: initialOffset.clamp(0.0, extent).toDouble(),
          extent: extent,
          pages: (1 + extent / viewport).ceil(),
          row: paddedRow,
        );
      },
    );
  }
}

class _PhaseBlock extends StatelessWidget {
  const _PhaseBlock({
    required this.phase,
    required this.number,
    required this.active,
    required this.firstWeek,
    required this.currentWeek,
  });
  final ProgramPhase phase;
  final int number, firstWeek;
  final int? currentWeek;
  final bool active;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final count = phase.durationWeeks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 20),
          child: Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            runAlignment: WrapAlignment.center,
            children: [
              Text(
                number.toString().padLeft(2, '0'),
                style: active ? theme.type.overline.accent : theme.type.overline.secondary,
              ),
              if (active)
                DecoratedBox(
                  decoration: BoxDecoration(color: theme.colors.bgAccentSubtle, borderRadius: BorderRadius.circular(9)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text('NOW', style: theme.type.overline.accent),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (count > 0)
          LayoutBuilder(
            builder: (context, bounds) {
              final width = bounds.maxWidth;
              final gap = count > 16 ? 2.0 : 4.0;
              final track = count <= 3
                  ? width
                  : count <= 8
                  ? math.min(width, count * 21.0 + (count - 1) * gap)
                  : math.min(width, 200.0);
              // On very long phases leave at least half the track for the bars.
              final spacing = math.min(gap, track / (2 * count));
              final done = (currentWeek ?? 0) - firstWeek + 1;
              return SizedBox(
                width: track,
                child: Row(
                  spacing: spacing,
                  children: [
                    for (var i = 0; i < count; i++)
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: i < done ? theme.colors.bgAccent : theme.colors.bgControlStrong,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const SizedBox(height: 6),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 8),
        Text(
          phase.title.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: active ? theme.type.h4.main : theme.type.h4.secondary,
        ),
        Text('Weeks $firstWeek–${firstWeek + count - 1}', style: theme.type.caption.secondary),
      ],
    );
  }
}

class _ScrollablePhases extends StatefulWidget {
  const _ScrollablePhases({
    super.key,
    required this.initialOffset,
    required this.extent,
    required this.pages,
    required this.row,
  });
  final double initialOffset, extent;
  final int pages;
  final Widget row;
  @override
  State<_ScrollablePhases> createState() => _ScrollablePhasesState();
}

class _ScrollablePhasesState extends State<_ScrollablePhases> {
  late final controller = ScrollController(initialScrollOffset: widget.initialOffset, keepScrollOffset: false);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return Column(
      children: [
        SingleChildScrollView(
          controller: controller,
          primary: false,
          scrollDirection: Axis.horizontal,
          child: widget.row,
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            final offset = controller.hasClients ? controller.offset : widget.initialOffset;
            final page = (offset.clamp(0.0, widget.extent) / widget.extent * (widget.pages - 1)).round();
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                for (var i = 0; i < widget.pages; i++)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == page ? colors.bgAccent : colors.bgControlStrong,
                    ),
                    child: const SizedBox.square(dimension: 4),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

@Preview(name: 'Program phases', size: Size(329, 120))
Widget programPhasesPreview() => Material(
  child: HomeProgramPhases(
    program: TrainingProgram(
      id: 'preview',
      title: 'Strength',
      status: 'active',
      startDate: DateTime(2026),
      durationWeeks: 12,
      currentWeek: 1,
      currentPhase: 1,
      phases: const [
        (title: 'Adaptation', durationWeeks: 4),
        (title: 'Build', durationWeeks: 4),
        (title: 'Peak', durationWeeks: 4),
      ],
      counts: (total: 0, finished: 0, skipped: 0),
    ),
  ),
);
