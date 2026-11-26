import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutJournalHeader extends StatelessWidget {
  const WorkoutJournalHeader({
    super.key,
    required this.title,
    required this.elapsed,
    required this.done,
    required this.total,
    required this.onClose,
  });
  final String title, elapsed;
  final int done, total;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: 44,
          child: UiKitGradientSurface(
            child: IconButton(
              tooltip: 'Collapse to video',
              onPressed: onClose,
              icon: RotatedBox(quarterTurns: 3, child: Assets.uikit.iconActiveBack.svg(width: 20, height: 20)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${title.toUpperCase()} · $elapsed',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WorkoutText.workoutDay,
              ),
              Text('WORKOUT LOG', maxLines: 1, overflow: TextOverflow.ellipsis, style: WorkoutText.journalTitle),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text.rich(
              TextSpan(
                text: '$done',
                style: WorkoutText.journalDone,
                children: [TextSpan(text: ' / $total', style: WorkoutText.journalTotal)],
              ),
            ),
            Text('sets', style: WorkoutText.caption),
          ],
        ),
      ],
    );
  }
}

typedef JournalBuilder = Widget Function(VoidCallback close);

class WorkoutJournalPanel extends StatefulWidget {
  const WorkoutJournalPanel({
    super.key,
    required this.insets,
    required this.dock,
    required this.headerBuilder,
    required this.groupsBuilder,
  });
  final EdgeInsets insets;
  final Widget dock;
  final JournalBuilder headerBuilder, groupsBuilder;

  static double dockHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    return math.max(64, 16 + scale.scale(20) + scale.scale(15));
  }

  @override
  State<WorkoutJournalPanel> createState() => _WorkoutJournalPanelState();
}

class _WorkoutJournalPanelState extends State<WorkoutJournalPanel> {
  final _sheet = DraggableScrollableController();
  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _settle(double target) {
    if (!_sheet.isAttached) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _sheet.jumpTo(target);
    } else {
      _sheet.animateTo(target, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    final dockHeight = WorkoutJournalPanel.dockHeight(context);
    final insets = widget.insets;
    return LayoutBuilder(
      builder: (context, box) {
        final minSize = ((dockHeight + insets.bottom + 16) / box.maxHeight).clamp(.01, .95);
        return DraggableScrollableSheet(
          controller: _sheet,
          initialChildSize: minSize,
          minChildSize: minSize,
          maxChildSize: 1,
          snap: true,
          snapAnimationDuration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 1 : 240),
          shouldCloseOnMinExtent: false,
          builder: (context, scroll) => AnimatedBuilder(
            animation: _sheet,
            builder: (context, _) {
              final extent = _sheet.isAttached ? _sheet.size : minSize;
              final t = ((extent - minSize) / (1 - minSize)).clamp(0.0, 1.0);
              final fade = Curves.easeOut.transform(t);
              final dockOpacity = (1 - t * 4).clamp(0.0, 1.0);
              final openHeight = insets.top + 32 + math.max(44.0, scale.scale(15) + scale.scale(32));
              final headerHeight = lerpDouble(dockHeight, openHeight, t)!;
              void close() => _settle(minSize);
              final radius = 32 * (1 - t);
              final background = WorkoutColors.header.withValues(alpha: fade);
              return PopScope(
                canPop: t == 0,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) close();
                },
                child: BlockSemantics(
                  blocking: t > 0,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: (insets.left + 16) * (1 - t),
                      right: (insets.right + 16) * (1 - t),
                      bottom: (insets.bottom + 16) * (1 - t),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Keep the video backdrop outside the fading dock contents and the scroll viewport.
                          if (t < 1)
                            UiKitBoundedBlur(
                              sigma: UiKitBoundedBlur.defaultSigma * (1 - t),
                              child: UiKitGradientSurface(radius: radius, child: const SizedBox.expand()),
                            ),
                          ColoredBox(
                            color: background,
                            child: RawScrollbar(
                              controller: scroll,
                              thumbVisibility: t == 1,
                              interactive: false,
                              thickness: 3,
                              radius: const Radius.circular(2),
                              thumbColor: WorkoutColors.white.withValues(alpha: .25),
                              padding: EdgeInsets.only(top: headerHeight + 6, right: 2, bottom: 6),
                              child: CustomScrollView(
                                controller: scroll,
                                physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                                slivers: [
                                  SliverPersistentHeader(
                                    pinned: true,
                                    delegate: _JournalHeaderDelegate(
                                      headerHeight,
                                      Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          if (t > 0) ColoredBox(color: background),
                                          if (t > .05)
                                            Opacity(
                                              opacity: fade,
                                              child: Align(
                                                alignment: Alignment.topCenter,
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    top: (insets.top + 13.5) * t,
                                                    left: 16 + insets.left * t,
                                                    right: 16 + insets.right * t,
                                                  ),
                                                  child: widget.headerBuilder(close),
                                                ),
                                              ),
                                            ),
                                          if (dockOpacity > 0)
                                            Opacity(
                                              opacity: dockOpacity,
                                              child: Align(
                                                alignment: Alignment.topCenter,
                                                child: GestureDetector(
                                                  onTap: () => _settle(1),
                                                  behavior: HitTestBehavior.opaque,
                                                  child: widget.dock,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (t > 0) ...[
                                    widget.groupsBuilder(close),
                                    SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 106)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _JournalHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _JournalHeaderDelegate(this.height, this.child);
  final double height;
  final Widget child;
  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;
  @override
  bool shouldRebuild(_JournalHeaderDelegate oldDelegate) => oldDelegate.child != child || oldDelegate.height != height;
}

@Preview(name: 'Workout journal header')
Widget workoutJournalHeaderPreview() => Material(
  child: WorkoutJournalHeader(title: 'Legs & glutes', elapsed: '18:24', done: 5, total: 17, onClose: () {}),
);
