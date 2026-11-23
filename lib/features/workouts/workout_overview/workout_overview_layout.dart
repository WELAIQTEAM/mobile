import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class OverviewStage {
  const OverviewStage({
    required this.title,
    required this.sectionTitle,
    required this.summary,
    required this.exerciseProgress,
    required this.cards,
  });
  final String title, sectionTitle, summary;
  final List<double> exerciseProgress;
  final List<Widget> cards;
}

class WorkoutOverviewLayout extends StatelessWidget {
  const WorkoutOverviewLayout({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.chips,
    this.description,
    required this.stages,
    required this.onBack,
    required this.onRefresh,
    required this.startLabel,
    this.onStart,
    this.onAdd,
  });
  final String title, eyebrow, startLabel;
  final String? description;
  final List<String> chips;
  final List<OverviewStage> stages;
  final VoidCallback onBack;
  final RefreshCallback onRefresh;
  final VoidCallback? onStart, onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      appBar: UiKitAppBar(
        onBack: onBack,
        toolbarHeight: 64,
        leadingWidth: 76,
        backButton: SizedBox.square(
          dimension: 44,
          child: UiKitGradientSurface(
            child: IconButton(
              tooltip: 'Back',
              onPressed: onBack,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              icon: Assets.uikit.chevronRight.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.textPrimary, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: ClipRect(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                UiKitButton.glowing(
                  label: startLabel,
                  onPressed: onStart,
                  leading: Assets.uikit.playTriangle.svg(width: 16, height: 16),
                ),
                const SizedBox(height: 12),
                UiKitButton.glass(
                  label: 'Add exercise',
                  onPressed: onAdd,
                  leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
                ),
              ],
            ),
          ),
        ),
      ),
      bodyBuilder: (context, insets) {
        final sides = EdgeInsets.only(left: 16 + insets.left, right: 16 + insets.right);
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRect(
                        child: LayoutBuilder(
                          builder: (context, box) => Stack(
                            fit: StackFit.expand,
                            children: [
                              Positioned(
                                top: -127 * box.maxWidth / 393,
                                left: 0,
                                right: 0,
                                child: Assets.workout.overviewFigma.image(
                                  fit: BoxFit.fitWidth,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      theme.background.withValues(alpha: .45),
                                      theme.background.withValues(alpha: 0),
                                      theme.background.withValues(alpha: .35),
                                      theme.background,
                                    ],
                                    stops: const [0, .25, .55, 1],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: sides.copyWith(top: math.max(162, insets.top + 12), bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          Text(eyebrow.toUpperCase(), style: theme.text.overviewEyebrow),
                          Text(title.toUpperCase(), style: theme.text.programTitle),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final label in chips)
                                UiKitGradientSurface(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                                    child: Text(label, style: theme.text.pillLabel),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: sides.copyWith(top: 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      if (description?.isNotEmpty == true) Text(description!, style: theme.text.programDescription),
                      if (stages.isNotEmpty) _StageTrack(stages: stages),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: sides.copyWith(top: 28),
                sliver: SliverToBoxAdapter(child: Text('EXERCISES', style: theme.text.sectionTitle)),
              ),
              if (stages.isEmpty)
                SliverPadding(
                  padding: sides.copyWith(top: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text('No exercises in this workout yet', style: theme.text.caption),
                  ),
                ),
              for (final stage in stages) ...[
                SliverPadding(
                  padding: sides.copyWith(top: 20, bottom: 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(stage.sectionTitle.toUpperCase(), style: theme.text.phaseLabel),
                  ),
                ),
                SliverPadding(
                  padding: sides,
                  sliver: SliverList.separated(
                    itemCount: stage.cards.length,
                    itemBuilder: (_, i) => stage.cards[i],
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ),
        );
      },
    );
  }
}

class _StageTrack extends StatelessWidget {
  const _StageTrack({required this.stages});
  final List<OverviewStage> stages;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 14), blurRadius: 28)],
      ),
      child: UiKitGradientSurface(
        panel: true,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              for (var start = 0; start < stages.length; start += 3)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = start; i < math.min(start + 3, stages.length); i++) ...[
                        if (i > start)
                          VerticalDivider(width: 17, thickness: 1, color: theme.textPrimary.withValues(alpha: .1)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((i + 1).toString().padLeft(2, '0'), style: theme.text.stageNumber),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 6,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _StageSegments(
                                    stages[i].exerciseProgress,
                                    theme.textPrimary.withValues(alpha: .16),
                                    theme.accent,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(stages[i].title.toUpperCase(), style: theme.text.stageTitle),
                              Text(stages[i].summary, style: theme.text.caption),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageSegments extends CustomPainter {
  const _StageSegments(this.exerciseProgress, this.trackColor, this.fillColor);
  final List<double> exerciseProgress;
  final Color trackColor, fillColor;
  @override
  void paint(Canvas canvas, Size size) {
    final count = exerciseProgress.length;
    if (count == 0) return;
    final gap = math.min(4.0, size.width / (2 * count));
    final width = (size.width - (count - 1) * gap) / count;
    final track = Paint()..color = trackColor;
    final fill = Paint()..color = fillColor;
    for (var i = 0; i < count; i++) {
      final left = i * (width + gap);
      final segment = RRect.fromRectAndRadius(Rect.fromLTWH(left, 0, width, size.height), const Radius.circular(3));
      final fraction = exerciseProgress[i];
      canvas.drawRRect(segment, fraction == 1 ? fill : track);
      if (fraction > 0 && fraction < 1) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(left, 0, width * fraction, size.height));
        canvas.drawRRect(segment, fill);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_StageSegments old) =>
      trackColor != old.trackColor || fillColor != old.fillColor || !listEquals(exerciseProgress, old.exerciseProgress);
}

@Preview(name: 'Workout overview')
Widget overviewPreview() => WorkoutOverviewLayout(
  title: 'Legs & glutes',
  eyebrow: 'Tuesday',
  chips: const ['8 exercises'],
  stages: const [],
  onBack: () {},
  onRefresh: () async {},
  startLabel: 'Start workout',
);
