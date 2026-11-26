import 'dart:math' as math;

import 'package:fitai/core/presentation/scroll_title_observer.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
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
    required this.startLabel,
    this.onStart,
  });
  final String title, eyebrow, startLabel;
  final String? description;
  final List<String> chips;
  final List<OverviewStage> stages;
  final VoidCallback onBack;
  final RefreshCallback onRefresh;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    const toolbarHeight = 68.0;
    return ScrollTitleObserver(
      topInset: MediaQuery.paddingOf(context).top,
      builder: (titleKey, showToolbar) => UiKitScaffold(
        backgroundColor: WorkoutColors.background,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(toolbarHeight),
          child: ValueListenableBuilder<bool>(
            valueListenable: showToolbar,
            builder: (context, visible, backButton) => UiKitAppBar(
              onBack: onBack,
              toolbarHeight: toolbarHeight,
              tinted: visible,
              title: visible
                  ? Text(
                      title.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: WorkoutText.workoutRowTitle,
                    )
                  : null,
              leadingWidth: 76,
              backButton: backButton,
            ),
            child: SizedBox.square(
              dimension: 44,
              child: UiKitGradientSurface(
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  icon: Assets.uikit.iconActiveBack.svg(
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(WorkoutColors.white, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ),
        ),
        extendBody: true,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 4, bottom: 20),
            child: WorkoutActionButton(
              label: startLabel,
              glowRadius: 24,
              onPressed: onStart,
              leading: Assets.uikit.playTriangle.svg(width: 16, height: 16),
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
                                        WorkoutColors.background.withValues(alpha: .45),
                                        WorkoutColors.background.withValues(alpha: 0),
                                        WorkoutColors.background.withValues(alpha: .35),
                                        WorkoutColors.background,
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
                        padding: sides.copyWith(top: math.max(166, insets.top + 12), bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 12,
                          children: [
                            Text(eyebrow.toUpperCase(), style: WorkoutText.overviewEyebrow),
                            Text(title.toUpperCase(), key: titleKey, style: WorkoutText.overviewTitle),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final label in chips)
                                  UiKitGradientSurface(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                                      child: Text(label, style: WorkoutText.pillLabel),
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
                        if (description?.isNotEmpty == true) Text(description!, style: WorkoutText.programDescription),
                        if (stages.isNotEmpty) _StageTrack(stages: stages),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: sides.copyWith(top: 28),
                  sliver: SliverToBoxAdapter(child: Text('EXERCISES', style: WorkoutText.sectionTitle)),
                ),
                if (stages.isEmpty)
                  SliverPadding(
                    padding: sides.copyWith(top: 20),
                    sliver: SliverToBoxAdapter(
                      child: Text('No exercises in this workout yet', style: WorkoutText.caption),
                    ),
                  ),
                for (final stage in stages) ...[
                  SliverPadding(
                    padding: sides.copyWith(top: 20, bottom: 8),
                    sliver: SliverToBoxAdapter(
                      child: Text(stage.sectionTitle.toUpperCase(), style: WorkoutText.phaseLabel),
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
                SliverToBoxAdapter(child: SizedBox(height: insets.bottom + 28)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StageTrack extends StatelessWidget {
  const _StageTrack({required this.stages});
  final List<OverviewStage> stages;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 14), blurRadius: 32)],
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
                        if (i > start) ...[
                          const SizedBox(width: 8),
                          Container(width: 1, color: WorkoutColors.white.withValues(alpha: .1)),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text((i + 1).toString().padLeft(2, '0'), style: WorkoutText.stageNumber),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 6,
                                width: double.infinity,
                                child: LayoutBuilder(
                                  builder: (context, box) => Row(
                                    spacing: math.min(4.0, box.maxWidth / (2 * math.max(1, stages[i].exerciseCount))),
                                    children: [
                                      for (var j = 0; j < stages[i].exerciseCount; j++)
                                        Expanded(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: WorkoutColors.white.withValues(alpha: .16),
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                            child: const SizedBox.expand(),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(stages[i].title.toUpperCase(), style: WorkoutText.stageTitle),
                              Text(
                                stages[i].summary ??
                                    '${stages[i].exerciseCount} ${stages[i].exerciseCount == 1 ? 'exercise' : 'exercises'}',
                                style: WorkoutText.caption,
                              ),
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
