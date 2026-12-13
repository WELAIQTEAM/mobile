import 'package:fitai/features/workouts/workout/workout_back_scope.dart';
import 'dart:math' as math;
import 'package:fitai/features/workouts/workout/video/workout_backdrop_snapshot.dart';

import 'dart:ui' show lerpDouble;
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widget_previews.dart';

class WorkoutJournalHeader extends StatelessWidget {
  const WorkoutJournalHeader({
    super.key,
    required this.onMore,
    required this.done,
    required this.total,
    required this.onClose,
  });
  final VoidCallback? onMore;
  final int done, total;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Row(
      children: [
        SizedBox.square(
          dimension: 44,
          child: UiKitGradientSurface(
            blur: false,
            child: IconButton(
              tooltip: 'Collapse to video',
              onPressed: onClose,
              icon: RotatedBox(quarterTurns: 3, child: Assets.uikit.iconActiveBack.svg(width: 20, height: 20)),
            ),
          ),
        ),
        const Spacer(),
        Text.rich(
          TextSpan(
            text: '$done',
            style: theme.type.h4.accent,
            children: [TextSpan(text: ' / $total sets', style: theme.type.caption.secondary)],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox.square(
          dimension: 44,
          child: UiKitGradientSurface(
            blur: false,
            child: IconButton(
              tooltip: 'Exercise actions',
              onPressed: onMore,
              icon: Assets.uikit.iconExerciseMore.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
              ),
            ),
          ),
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
    required this.onBack,
    required this.content,
    this.headerContentHeight = 44,
    this.headerTop = 12,
    this.dockBlur = 2,
    this.opaqueHeader = true,
  });
  final double headerContentHeight, headerTop, dockBlur;
  final bool opaqueHeader;
  final EdgeInsets insets;
  final Widget dock;
  final JournalBuilder headerBuilder;
  final VoidCallback onBack;
  final Widget content;

  static const double dockBottomGap = 20;

  static double dockHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    return math.max(64, 20 + scale.scale(20) + scale.scale(15));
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
    final theme = UiKitTheme.of(context);
    final dockHeight = WorkoutJournalPanel.dockHeight(context);
    final insets = widget.insets;
    // A full-height journal is opaque and can be cached under a modal menu.
    final covered = ModalRoute.isCurrentOf(context) == false && _sheet.isAttached && _sheet.size == 1;
    return WorkoutBackdropSnapshot(
      frozen: covered,
      child: LayoutBuilder(
        builder: (context, box) {
          final minSize = ((dockHeight + insets.bottom + WorkoutJournalPanel.dockBottomGap) / box.maxHeight).clamp(
            .01,
            .95,
          );
          // Only the header geometry and opacity change while the sheet moves.
          late final header = widget.headerBuilder(() => _settle(minSize));
          return WorkoutBackScope(
            onBack: () {
              if (_sheet.isAttached && _sheet.size > minSize) {
                _settle(minSize);
              } else {
                widget.onBack();
              }
            },
            child: DraggableScrollableSheet(
              controller: _sheet,
              initialChildSize: minSize,
              minChildSize: minSize,
              maxChildSize: 1,
              snap: true,
              snapAnimationDuration: Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 1 : 240),
              shouldCloseOnMinExtent: false,
              builder: (context, scroll) => AnimatedBuilder(
                animation: _sheet,
                // Lay out the journal at its open width once. Its moving outline
                // clips the content during the transition.
                child: SliverToBoxAdapter(
                  child: OverflowBox(
                    fit: OverflowBoxFit.deferToChild,
                    minWidth: box.maxWidth,
                    maxWidth: box.maxWidth,
                    child: RepaintBoundary(child: widget.content),
                  ),
                ),
                builder: (context, groups) {
                  final extent = _sheet.isAttached ? _sheet.size : minSize;
                  final t = ((extent - minSize) / (1 - minSize)).clamp(0.0, 1.0);
                  final fade = Curves.easeOut.transform(t);
                  final dockOpacity = (1 - t * 4).clamp(0.0, 1.0);
                  final openHeight = insets.top + widget.headerTop + widget.headerContentHeight + 16;
                  final headerHeight = lerpDouble(dockHeight, openHeight, t)!;
                  final radius = 32 * (1 - t);
                  final background = theme.colors.bgMain.withValues(alpha: fade);
                  return BlockSemantics(
                    blocking: t > 0,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: (insets.left + 16) * (1 - t),
                        right: (insets.right + 16) * (1 - t),
                        bottom: (insets.bottom + WorkoutJournalPanel.dockBottomGap) * (1 - t),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(radius),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Keep the video backdrop outside the fading dock contents and the scroll viewport.
                            if (dockOpacity > 0)
                              UiKitBoundedBlur(
                                sigma: widget.dockBlur * dockOpacity,
                                child: UiKitGradientSurface(
                                  radius: radius,
                                  blur: false,
                                  child: const SizedBox.expand(),
                                ),
                              )
                            else if (t < 1)
                              DecoratedBox(decoration: BoxDecoration(gradient: theme.glassFill)),
                            ColoredBox(
                              color: background,
                              child: CustomPaint(
                                painter: t == 1
                                    ? _JournalGlow(theme.journalAccentGlow, theme.journalCoolGlow, insets.top)
                                    : null,
                                child: RawScrollbar(
                                  controller: scroll,
                                  thumbVisibility: false,
                                  interactive: false,
                                  thickness: 3,
                                  radius: const Radius.circular(2),
                                  thumbColor: theme.colors.textMain.withValues(alpha: .25),
                                  padding: EdgeInsets.only(top: headerHeight + 6, right: 2, bottom: 6),
                                  child: CustomScrollView(
                                    controller: scroll,
                                    physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                                    slivers: [
                                      SliverPersistentHeader(
                                        pinned: true,
                                        delegate: _JournalHeaderDelegate(
                                          headerHeight,
                                          opaque: widget.opaqueHeader && t == 1,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              if (t > .05)
                                                Opacity(
                                                  opacity: fade,
                                                  child: Align(
                                                    alignment: Alignment.topCenter,
                                                    child: Padding(
                                                      padding: EdgeInsets.only(
                                                        top: (insets.top + widget.headerTop) * t,
                                                        left: 16 + insets.left * t,
                                                        right: 16 + insets.right * t,
                                                      ),
                                                      child: header,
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
                                        groups!,
                                        SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 12)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _JournalGlow extends CustomPainter {
  const _JournalGlow(this.accent, this.cool, this.top);
  final Color accent, cool;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    canvas.drawOval(Rect.fromLTWH(size.width - 223, top + 76, 200, 90), paint..color = accent);
    canvas.drawOval(Rect.fromLTWH(30, top + 76, 170, 90), paint..color = cool);
  }

  @override
  bool shouldRepaint(_JournalGlow old) => old.accent != accent || old.cool != cool || old.top != top;
}

class _JournalHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _JournalHeaderDelegate(this.height, {required this.opaque, required this.child});
  final bool opaque;
  final double height;
  final Widget child;
  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      opaque || overlapsContent ? ColoredBox(color: UiKitTheme.of(context).colors.bgMain, child: child) : child;
  @override
  bool shouldRebuild(_JournalHeaderDelegate oldDelegate) =>
      oldDelegate.child != child || oldDelegate.height != height || oldDelegate.opaque != opaque;
}

@Preview(name: 'Workout journal header')
Widget workoutJournalHeaderPreview() => Material(
  child: WorkoutJournalHeader(onMore: () {}, done: 5, total: 17, onClose: () {}),
);
