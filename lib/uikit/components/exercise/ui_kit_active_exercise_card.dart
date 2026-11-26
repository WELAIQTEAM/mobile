import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitActiveExerciseCard extends StatelessWidget {
  const UiKitActiveExerciseCard({
    super.key,
    required this.title,
    required this.log,
    this.note,
    this.onNote,
    this.image,
    this.badge,
    this.insideGroup = false,
    this.current = false,
    this.onTap,
    this.onActions,
  });

  final String title;
  final String? note;
  final VoidCallback? onNote;
  final Widget log;
  final ImageProvider? image;
  final String? badge;
  final bool insideGroup;
  final bool current;
  final VoidCallback? onTap;
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final hasNote = note?.trim().isNotEmpty == true;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Row(
            children: [
              if (badge != null) ...[
                UiKitExerciseBadge(label: badge!, useOverviewTypography: true),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: UiKitExerciseItem(
                  title: title,
                  subtitle: hasNote ? '' : 'Add a note',
                  onSubtitleTap: onNote,
                  subtitleLeading: Assets.uikit.iconActivePen.svg(
                    width: 12,
                    height: 12,
                    colorFilter: ColorFilter.mode(WorkoutColors.muted, BlendMode.srcIn),
                  ),
                  image: image,
                  imageBackgroundColor: WorkoutColors.white.withValues(alpha: .06),
                  imageSize: 48,
                  imageFilterQuality: FilterQuality.high,
                  imageRadius: 12,
                  imageSpacing: 12,
                  titleMaxLines: 1,
                  titleStyle: WorkoutText.featuredExerciseTitle,
                  subtitleStyle: WorkoutText.caption,
                  subtitleSpacing: 4,
                  trailing: SizedBox(
                    width: 40,
                    height: 48,
                    child: IconButton(
                      tooltip: 'Exercise actions',
                      onPressed: onActions,
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerRight,
                      icon: Assets.uikit.iconExerciseMore.svg(
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(WorkoutColors.muted, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (hasNote) ...[
          Material(
            color: WorkoutColors.white.withValues(alpha: .04),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: WorkoutColors.divider),
            ),
            child: InkWell(
              onTap: onNote,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Assets.uikit.iconActivePen.svg(
                      width: 18,
                      height: 18,
                      colorFilter: const ColorFilter.mode(WorkoutColors.accent, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(note!, style: WorkoutText.noteBody)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        log,
      ],
    );
    if (insideGroup) return body;

    return WorkoutExerciseSurface(
      radius: 24,
      borderColor: current ? WorkoutColors.accent.withValues(alpha: .45) : WorkoutColors.panelBorder,
      child: Padding(padding: const EdgeInsets.all(17), child: body),
    );
  }
}

class UiKitActiveSuperset extends StatelessWidget {
  const UiKitActiveSuperset({
    super.key,
    required this.title,
    required this.exercises,
    this.showTitleWithCount = false,
    this.roundsLabel,
    this.skippedLabel,
  });
  final String title;
  final bool showTitleWithCount;
  final String? roundsLabel, skippedLabel;
  final List<UiKitActiveExerciseCard> exercises;

  @override
  Widget build(BuildContext context) {
    return WorkoutExerciseSurface(
      borderColor: exercises.any((exercise) => exercise.current)
          ? WorkoutColors.accent.withValues(alpha: .45)
          : WorkoutColors.panelBorder,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: showTitleWithCount ? WrapAlignment.spaceBetween : WrapAlignment.start,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Assets.uikit.iconLoop.svg(
                      width: 14,
                      height: 14,
                      colorFilter: ColorFilter.mode(WorkoutColors.accent, BlendMode.srcIn),
                    ),
                    if (roundsLabel == null || showTitleWithCount)
                      Flexible(child: Text(title.toUpperCase(), style: WorkoutText.supersetLabel)),
                  ],
                ),
                if (roundsLabel != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: WorkoutColors.white.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Wrap(
                        spacing: 4,
                        children: [
                          Text(roundsLabel!, style: WorkoutText.roundCount),
                          if (skippedLabel != null) Text('· $skippedLabel', style: WorkoutText.skippedRounds),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            for (var i = 0; i < exercises.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: WorkoutColors.divider),
              exercises[i],
            ],
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Active superset')
Widget uiKitActiveSupersetPreview() => const UiKitActiveSuperset(
  title: 'Superset 1 · 3 rounds',
  exercises: [
    UiKitActiveExerciseCard(insideGroup: true, badge: 'A1', title: 'Romanian deadlift', log: SizedBox.shrink()),
  ],
);

@Preview(name: 'Active workout exercise')
Widget uiKitActiveExerciseCardPreview() => SizedBox(
  width: 361,
  child: UiKitActiveExerciseCard(
    title: 'Cat-cow',
    log: UiKitSetLog(
      listStyle: true,
      firstColumnLabel: 'SEC',
      rows: const [
        UiKitSetRow.completed(listStyle: true, number: 1, target: '45 sec × 5', firstValue: '45', secondValue: '5'),
      ],
      onAddSet: () {},
    ),
  ),
);
