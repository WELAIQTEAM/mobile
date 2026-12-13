import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class TechniqueDock extends StatelessWidget {
  const TechniqueDock({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return SizedBox(
      height: WorkoutJournalPanel.dockHeight(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 21),
        child: Row(
          children: [
            Expanded(child: Text('Technique tips', style: theme.type.body.main)),
            Assets.uikit.iconOpenLog.svg(
              width: 18,
              height: 18,
              colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
            ),
          ],
        ),
      ),
    );
  }
}

class TechniquePanel extends StatelessWidget {
  const TechniquePanel({
    super.key,
    required this.exercise,
    required this.insets,
    required this.dock,
    required this.onBack,
  });
  final Exercise exercise;
  final EdgeInsets insets;
  final Widget dock;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final url = exercise.imageUrl?.trim() ?? '';
    final placeholder = ColoredBox(
      color: theme.colors.bgSecondary,
      child: Icon(Icons.fitness_center, color: theme.colors.textSecondary),
    );
    return WorkoutJournalPanel(
      insets: insets,
      dock: dock,
      onBack: onBack,
      headerTop: 8,
      dockBlur: 8,
      opaqueHeader: false,
      headerContentHeight: 72,
      headerBuilder: (close) => Row(
        spacing: 12,
        children: [
          SizedBox.square(
            dimension: 44,
            child: UiKitGradientSurface(
              blur: false,
              child: IconButton(
                tooltip: 'Collapse to video',
                onPressed: close,
                icon: RotatedBox(quarterTurns: 3, child: Assets.uikit.iconActiveBack.svg(width: 20, height: 20)),
              ),
            ),
          ),
          SizedBox.square(
            dimension: 72,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: url.isEmpty
                  ? placeholder
                  : Image(
                      image: CachedNetworkImageProvider(url),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
          Expanded(
            child: Text(
              exercise.name.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.type.h2.main,
            ),
          ),
        ],
      ),
      content: Padding(
        padding: EdgeInsets.only(left: 16 + insets.left, right: 16 + insets.right, top: 8),
        child: _Tips(exercise),
      ),
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips(this.exercise);
  final Exercise exercise;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final instruction = exercise.instructionText?.trim() ?? '';
    final description = exercise.description?.trim() ?? '';
    final warning = exercise.warning?.trim() ?? '';
    final steps = instruction
        .split(RegExp(r'(?:^|\s+)\d+[.)]\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    Widget section(String label, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.type.overline.secondary),
        const SizedBox(height: 8),
        WorkoutExerciseSurface(
          child: Padding(padding: const EdgeInsets.all(17), child: child),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        if (steps.isNotEmpty)
          section(
            'KEY CUES',
            Column(
              spacing: 24,
              children: [
                for (final (index, step) in steps.indexed)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text((index + 1).toString().padLeft(2, '0'), style: theme.type.caption.accent),
                      ),
                      Expanded(child: Text(step, style: theme.type.body.main)),
                    ],
                  ),
              ],
            ),
          )
        else if (description.isNotEmpty)
          section('DESCRIPTION', Text(description, style: theme.type.body.main))
        else if (warning.isEmpty)
          Text('Technique tips are unavailable for this exercise.', style: theme.type.body.secondary),
        if (warning.isNotEmpty) section('COMMON MISTAKES', Text(warning, style: theme.type.body.main)),
      ],
    );
  }
}
