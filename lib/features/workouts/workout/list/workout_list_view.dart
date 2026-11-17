import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/features/workouts/presentation/superset_label.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:fitai/features/workouts/presentation/rest_duration_format.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A second presentation of the same live workout session.
class WorkoutListView extends StatelessWidget {
  const WorkoutListView({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onOpenExercise,
    required this.setsForExercise,
  });

  final WorkoutViewState state;
  final WorkoutViewModel viewModel;
  final ValueChanged<int> onOpenExercise;
  final ExerciseSetsViewModel Function(String) setsForExercise;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ListView.builder(
      padding: EdgeInsets.only(top: 12, bottom: MediaQuery.paddingOf(context).bottom + 24),
      itemCount: state.exercises.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
            child: Text(state.workoutTitle, style: theme.text.s24Line32.w700.primary),
          );
        }
        final exerciseIndex = index - 1;
        final item = state.exercises[exerciseIndex];
        final selected = exerciseIndex == state.exerciseIndex;
        final supersetId = item.planned.supersetId;
        final isSuperset = supersetId != null && supersetId.isNotEmpty;
        final startsSuperset =
            isSuperset && (exerciseIndex == 0 || state.exercises[exerciseIndex - 1].planned.supersetId != supersetId);
        final endsSuperset =
            isSuperset &&
            (exerciseIndex == state.exercises.length - 1 ||
                state.exercises[exerciseIndex + 1].planned.supersetId != supersetId);
        var supersetNumber = 0;
        if (startsSuperset) {
          for (var i = 0; i <= exerciseIndex; i++) {
            final id = state.exercises[i].planned.supersetId;
            if (id != null && id.isNotEmpty && (i == 0 || state.exercises[i - 1].planned.supersetId != id)) {
              supersetNumber++;
            }
          }
        }
        final counts = <int>{};
        if (startsSuperset) {
          for (
            var i = exerciseIndex;
            i < state.exercises.length && state.exercises[i].planned.supersetId == supersetId;
            i++
          ) {
            counts.add(state.exercises[i].planned.workingSets.length);
          }
        }
        final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
        final horizontalPadding = isSuperset ? 0.0 : 16.0;
        return Padding(
          padding: EdgeInsets.only(
            left: isSuperset ? 16 : 0,
            right: isSuperset ? 16 : 0,
            bottom: !isSuperset || endsSuperset ? 24 : 0,
          ),
          child: Container(
            decoration: isSuperset
                ? BoxDecoration(
                    border: Border(left: BorderSide(color: theme.accent, width: 2)),
                  )
                : null,
            padding: EdgeInsets.only(left: isSuperset ? 8 : 0, bottom: isSuperset && !endsSuperset ? 20 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (startsSuperset) ...[
                  Text(
                    (rounds == null
                            ? 'Суперсет $supersetNumber'
                            : 'Суперсет $supersetNumber · $rounds ${supersetRoundLabel(rounds)}')
                        .toUpperCase(),
                    style: theme.text.s10.w400.primary.copyWith(color: theme.textMuted),
                  ),
                  const SizedBox(height: 8),
                ],
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: state.isBusy ? null : () => onOpenExercise(exerciseIndex),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: FitImage(url: item.exercise.imageUrl, width: 60, height: 60),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.exercise.name, style: theme.text.s16.w600.primary),
                                UiKitButton(
                                  label: 'Добавить заметку',
                                  onPressed: () {},
                                  leading: SvgPicture.asset(Assets.uikit.iconNote.path),
                                  size: UiKitButtonSize.small,
                                  width: UiKitButtonWidth.content,
                                  variant: UiKitButtonVariant.text,
                                ),
                              ],
                            ),
                          ),
                          UiKitIconButton(
                            iconAsset: Assets.uikit.iconMore.path,
                            label: 'Действия с упражнением',
                            onPressed: state.isBusy ? null : () => viewModel.showExerciseActions(exerciseIndex),
                            variant: UiKitIconButtonVariant.plain,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: ExerciseSetsView(
                    viewModel: setsForExercise(item.planned.id),
                    showRest: true,
                    restLabel: 'Отдых: ${formatRestDuration(state.restDurations[item.planned.id] ?? Duration.zero)}',
                    onRest: () => viewModel.chooseRestDuration(exerciseIndex),
                  ),
                ),
                if (selected && state.phase == WorkoutPhase.rest) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                    child: TextButton(
                      onPressed: state.isBusy ? null : viewModel.startNextSet,
                      child: Text('Продолжить · ${state.seconds} с'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
