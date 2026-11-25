import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutReplaceExercisePage extends StatefulWidget with HasInitialParams {
  const WorkoutReplaceExercisePage({super.key, required this.initialParams});

  @override
  final WorkoutReplaceExerciseInitialParams initialParams;

  @override
  State<WorkoutReplaceExercisePage> createState() => _WorkoutReplaceExercisePageState();
}

class _WorkoutReplaceExercisePageState extends State<WorkoutReplaceExercisePage>
    with
        ViewModelStateMixinAuto<
          WorkoutReplaceExerciseViewState,
          WorkoutReplaceExerciseViewModel,
          WorkoutReplaceExercisePage
        > {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final theme = UiKitTheme.of(context);
      final current = state.exercise;
      final subtitle = current == null ? '' : _setsDescription(current);
      return PopScope(
        canPop: !state.isSaving,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Material(
            color: theme.menuSheetSurface,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              left: false,
              right: false,
              minimum: const EdgeInsets.only(top: 32, bottom: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Заменить упражнение', style: theme.text.s20.w700.primary),
                    ),
                    const SizedBox(height: 8),
                    if (current != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(12)),
                          child: UiKitExerciseItem(
                            title: subtitle.isEmpty ? current.exercise.name : '${current.exercise.name} • $subtitle',
                            subtitle: 'Текущее упражнение',
                            image: _image(current.exercise.imageUrl),
                            imageSize: 52,
                            titleMaxLines: 1,
                            subtitleStyle: theme.text.s12.w400.primary.copyWith(color: theme.textMuted),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Варианты замены', style: theme.text.s14.w600.primary),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: state.isLoading
                            ? const _AlternativesSkeleton()
                            : state.hasError
                            ? Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: TextButton(
                                  onPressed: viewModel.load,
                                  child: const Text('Не удалось загрузить. Повторить'),
                                ),
                              )
                            : state.alternatives.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text('Подходящих замен пока нет', style: theme.text.s14Muted),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: state.alternatives.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final item = state.alternatives[index];
                                  final selected = state.selectedId == item.id;
                                  return Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: state.isSaving ? null : () => viewModel.select(item.id),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: UiKitExerciseItem(
                                                title: item.name,
                                                subtitle: subtitle,
                                                image: _image(state.details[item.id]?.imageUrl),
                                                titleStyle: theme.text.s14.w600.primary,
                                                subtitleStyle: theme.text.s12.w400.primary.copyWith(
                                                  color: theme.textMuted,
                                                ),
                                                titleMaxLines: 2,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              width: 20,
                                              height: 20,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(color: selected ? theme.accent : theme.textMuted),
                                              ),
                                              alignment: Alignment.center,
                                              child: selected
                                                  ? Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        color: theme.accent,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    )
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: UiKitButton.glowing(
                        label: 'Заменить упражнение',
                        onPressed: state.selectedId == null || state.isSaving ? null : viewModel.save,
                        loading: state.isSaving,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _AlternativesSkeleton extends StatelessWidget {
  const _AlternativesSkeleton();

  @override
  Widget build(BuildContext context) => UiKitShimmer(
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => const Row(
        children: [
          UiKitShimmerBlock(width: 60, height: 60),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiKitShimmerBlock(width: 160, height: 14),
                SizedBox(height: 6),
                UiKitShimmerBlock(width: 100, height: 12),
              ],
            ),
          ),
          SizedBox(width: 8),
          UiKitShimmerBlock(width: 20, height: 20, radius: 10),
        ],
      ),
    ),
  );
}

String _setsDescription(WorkoutExercise exercise) {
  final sets = exercise.planned.workingSets;
  if (sets.isEmpty) return '';
  final first = sets.first;
  final count = sets.length;
  final suffix = count % 10 == 1 && count % 100 != 11
      ? 'подход'
      : count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 12 || count % 100 > 14)
      ? 'подхода'
      : 'подходов';
  final sameDuration =
      first.targetDurationSec != null && sets.every((set) => set.targetDurationSec == first.targetDurationSec);
  final sameReps =
      first.minReps != null && sets.every((set) => set.minReps == first.minReps && set.maxReps == first.maxReps);
  final target = sameDuration
      ? '${first.targetDurationSec} с'
      : sameReps
      ? '${first.minReps} повт.'
      : null;
  return target == null ? '$count $suffix' : '$target × $count $suffix';
}

ImageProvider? _image(String? url) => url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
