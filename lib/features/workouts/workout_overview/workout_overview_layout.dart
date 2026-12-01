import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class OverviewStage {
  const OverviewStage({
    required this.title,
    required this.sectionTitle,
    this.summary,
    required this.exerciseCount,
    required this.cards,
  });
  final String title, sectionTitle;
  final String? summary;
  final int exerciseCount;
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
    required this.startButton,
  });
  final String title, eyebrow;
  final String? description;
  final List<String> chips;
  final List<OverviewStage> stages;
  final VoidCallback onBack;
  final RefreshCallback onRefresh;
  final Widget startButton;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final scale = MediaQuery.sizeOf(context).width / 393;
    return UiKitScaffold(
      backgroundColor: theme.colors.bgMain,
      appBar: workoutOverviewAppBar(context, onBack),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: ClipRect(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                startButton,
                WorkoutActionButton(
                  label: 'Add exercise',
                  secondary: true,
                  boundedBlur: true,
                  onPressed: null,
                  retainAppearanceWhenDisabled: true,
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
                    Positioned(
                      top: -127 * scale,
                      left: 0,
                      right: 0,
                      child: Assets.workout.overviewFigma.image(
                        fit: BoxFit.fitWidth,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              theme.colors.bgMain.withValues(alpha: .45),
                              theme.colors.bgMain.withValues(alpha: 0),
                              theme.colors.bgMain.withValues(alpha: .35),
                              theme.colors.bgMain,
                            ],
                            stops: const [0, .25, .55, 1],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: sides.copyWith(top: math.max(175, insets.top + 12), bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(eyebrow.toUpperCase(), style: theme.type.overline.accent),
                          const SizedBox(height: 4),
                          Text(title.toUpperCase(), style: theme.type.workoutHero.main),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final label in chips) UiKitChip(label: label, boundedBlur: true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: sides.copyWith(top: 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      if (description?.isNotEmpty == true) Text(description!, style: theme.type.body.main),
                      if (stages.isNotEmpty) _StageTrack(stages: stages),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: sides.copyWith(top: 28),
                sliver: SliverToBoxAdapter(child: Text('EXERCISES', style: theme.type.h2.main)),
              ),
              if (stages.isEmpty)
                SliverPadding(
                  padding: sides.copyWith(top: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text('No exercises in this workout yet', style: theme.type.caption.secondary),
                  ),
                ),
              for (final (index, stage) in stages.indexed) ...[
                SliverPadding(
                  padding: sides.copyWith(top: index == 0 ? 12 : 20, bottom: 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(stage.sectionTitle.toUpperCase(), style: theme.type.overline.secondary),
                  ),
                ),
                SliverPadding(
                  padding: sides,
                  sliver: SliverList.separated(
                    itemCount: stage.cards.length,
                    itemBuilder: (_, i) => stage.cards[i],
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 28)),
            ],
          ),
        );
      },
    );
  }
}

UiKitAppBar workoutOverviewAppBar(BuildContext context, VoidCallback onBack) => UiKitAppBar(
  onBack: onBack,
  toolbarHeight: 68,
  leadingWidth: 76,
  backButton: SizedBox.square(
    dimension: 44,
    child: UiKitGradientSurface(
      boundedBlur: true,
      child: IconButton(
        tooltip: 'Back',
        onPressed: onBack,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: Assets.uikit.iconActiveBack.svg(
          width: 20,
          height: 20,
          colorFilter: ColorFilter.mode(UiKitTheme.of(context).colors.textMain, BlendMode.srcIn),
        ),
      ),
    ),
  ),
);

class OverviewStartButton extends StatelessWidget {
  const OverviewStartButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => WorkoutActionButton(
    label: label,
    glowRadius: UiKitTheme.of(context).accentGlow.blurRadius,
    onPressed: onPressed,
    leading: Assets.uikit.playTriangle.svg(width: 16, height: 16),
  );
}

class _StageTrack extends StatelessWidget {
  const _StageTrack({required this.stages});
  final List<OverviewStage> stages;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ClipRect(
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: [theme.panelShadow]),
        child: UiKitGradientSurface(
          panel: true,
          blur: false,
          radius: 20,
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              spacing: 8,
              children: [
                for (var start = 0; start < stages.length; start += 3)
                  Table(
                    columnWidths: const {1: FixedColumnWidth(17), 3: FixedColumnWidth(17)},
                    children: [
                      TableRow(
                        children: [
                          for (var i = start; i < math.min(start + 3, stages.length); i++) ...[
                            if (i > start)
                              TableCell(
                                verticalAlignment: TableCellVerticalAlignment.fill,
                                child: VerticalDivider(width: 17, thickness: 1, color: theme.colors.borderMain),
                              ),
                            _StageColumn(index: i, stage: stages[i]),
                          ],
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StageColumn extends StatelessWidget {
  const _StageColumn({required this.index, required this.stage});
  final int index;
  final OverviewStage stage;

  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    final count = stage.exerciseCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text((index + 1).toString().padLeft(2, '0'), style: type.overline.secondary),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(height: 6, child: UiKitWorkoutScale(segments: List.filled(count, WorkoutSegmentState.waiting))),
        const SizedBox(height: 8),
        Text(stage.title.toUpperCase(), style: type.h4.main),
        Text(stage.summary ?? '$count ${count == 1 ? 'exercise' : 'exercises'}', style: type.caption.secondary),
      ],
    );
  }
}

@Preview(name: 'Workout overview')
Widget overviewPreview() => WorkoutOverviewLayout(
  title: 'Legs & glutes',
  eyebrow: 'Tuesday',
  chips: const ['8 exercises'],
  stages: const [],
  onBack: () {},
  onRefresh: () async {},
  startButton: const OverviewStartButton(label: 'Start workout', onPressed: null),
);
