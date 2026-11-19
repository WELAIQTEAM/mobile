import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/journal/details/workout_journal_details_view_model.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/presentation/superset_label.dart';
import 'package:fitai/features/workouts/presentation/workout_muscle_images.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_image_strip.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_superset.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class WorkoutJournalDetailsPage extends StatefulWidget with HasInitialParams {
  const WorkoutJournalDetailsPage({super.key, required this.initialParams});
  @override
  final WorkoutJournalDetailsInitialParams initialParams;
  @override
  State<WorkoutJournalDetailsPage> createState() => _WorkoutJournalDetailsPageState();
}

class _WorkoutJournalDetailsPageState extends State<WorkoutJournalDetailsPage>
    with
        ViewModelStateMixinAuto<
          WorkoutJournalDetailsViewState,
          WorkoutJournalDetailsViewModel,
          WorkoutJournalDetailsPage
        > {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final theme = UiKitTheme.of(context);
      final workout = state.workout;
      final date = workout == null ? null : journalDate(workout);
      return UiKitScaffold(
        backgroundColor: theme.background,
        appBar: UiKitAppBar(
          onBack: viewModel.navigateBack,
          blur: true,
          toolbarHeight: 46,
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(24) * 32 / 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        workout?.title ?? 'Тренировка',
                        style: theme.text.s24Line32.w700.primary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (date != null)
                      Text(' • ${journalShortDate(date)}', style: theme.text.s14.w400.primary, maxLines: 1),
                  ],
                ),
              ),
            ),
          ),
        ),
        bodyBuilder: (context, insets) => state.isLoading
            ? Padding(
                padding: insets,
                child: const Center(child: CircularProgressIndicator()),
              )
            : state.hasError || workout == null
            ? Padding(
                padding: insets,
                child: Center(
                  child: TextButton(
                    onPressed: viewModel.load,
                    child: const Text('Не удалось загрузить тренировку. Повторить'),
                  ),
                ),
              )
            : _content(workout, insets),
      );
    },
  );

  Widget _content(Workout workout, EdgeInsets insets) {
    final theme = UiKitTheme.of(context);
    final images = workoutMuscleImages(workout);
    final exercises = {for (final exercise in workout.exercises) exercise.id: exercise};
    final plans = {for (final plan in workout.plan) plan.id: plan};
    final executions = [...workout.executions]..sort((a, b) => (a.position ?? 999999).compareTo(b.position ?? 999999));
    final visible = executions.where((execution) => execution.sets.isNotEmpty).toList();
    final children = <Widget>[];
    var index = 0;
    var supersetNumber = 0;
    while (index < visible.length) {
      final execution = visible[index];
      Exercise? exerciseFor(WorkoutExerciseExecution item) =>
          exercises[item.actualExerciseId] ?? exercises[plans[item.plannedExerciseId]?.exerciseId];
      final supersetId = plans[execution.plannedExerciseId]?.supersetId;
      if (supersetId == null || supersetId.isEmpty) {
        children.add(_exercise(execution, plans[execution.plannedExerciseId], exerciseFor(execution)));
        index++;
      } else {
        final group = <WorkoutExerciseExecution>[];
        while (index < visible.length && plans[visible[index].plannedExerciseId]?.supersetId == supersetId) {
          group.add(visible[index++]);
        }
        final counts = group.map((e) => plans[e.plannedExerciseId]?.workingSets.length ?? 0).toSet();
        final rounds = counts.length == 1 && counts.first > 0 ? counts.first : null;
        final label = rounds == null
            ? 'Суперсет ${++supersetNumber}'
            : 'Суперсет ${++supersetNumber} · $rounds ${supersetRoundLabel(rounds)}';
        children.add(
          UiKitSuperset(
            label: label,
            readOnly: true,
            items: [
              for (final item in group)
                UiKitSupersetItemData(
                  title: exerciseFor(item)?.name ?? 'Упражнение',
                  subtitle: '',
                  image: _image(exerciseFor(item)),
                  details: _sets(item, plans[item.plannedExerciseId]),
                ),
            ],
          ),
        );
      }
      children.add(const SizedBox(height: 20));
    }
    final duration = workout.duration;
    return ListView(
      padding: EdgeInsets.only(
        left: insets.left + 16,
        top: insets.top + 8,
        right: insets.right + 16,
        bottom: insets.bottom + 24,
      ),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            if (duration != null)
              UiKitChip(
                label: _duration(duration),
                variant: UiKitChipVariant.success,
                icon: SvgPicture.asset(
                  Assets.uikit.journalTime.path,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(theme.textPrimary, BlendMode.srcIn),
                ),
              ),
            UiKitChip(
              label: '${journalNumber(journalVolume(workout))} кг',
              variant: UiKitChipVariant.success,
              icon: SvgPicture.asset(
                Assets.uikit.journalWeight.path,
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.textPrimary, BlendMode.srcIn),
              ),
            ),
          ],
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 16),
          UiKitImageStrip(images: images, height: 56),
        ],
        const SizedBox(height: 24),
        if (visible.isEmpty) Text('Нет записанных подходов', style: theme.text.s14.w400.secondary),
        ...children,
      ],
    );
  }

  Widget _exercise(WorkoutExerciseExecution execution, PlannedExercise? plan, Exercise? exercise) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      UiKitExerciseItem(title: exercise?.name ?? 'Упражнение', subtitle: '', image: _image(exercise)),
      const SizedBox(height: 8),
      _sets(execution, plan),
    ],
  );

  Widget _sets(WorkoutExerciseExecution execution, PlannedExercise? plan) {
    final plannedSets = {for (final set in plan?.sets ?? <PlannedSet>[]) set.id: set};
    final sets = [...execution.sets]..sort((a, b) => (a.position ?? 999999).compareTo(b.position ?? 999999));
    return Column(
      children: [
        for (var i = 0; i < sets.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          if (sets[i].outcome == WorkoutSetOutcome.skipped)
            UiKitSetRow.skipped(
              number: i + 1,
              target: _target(plannedSets[sets[i].plannedSetId]),
              firstValue: _firstValue(sets[i]),
              secondValue: _secondValue(sets[i]),
            )
          else
            UiKitSetRow.completed(
              number: i + 1,
              target: _target(plannedSets[sets[i].plannedSetId]),
              firstValue: _firstValue(sets[i]),
              secondValue: _secondValue(sets[i]),
            ),
        ],
      ],
    );
  }
}

ImageProvider? _image(Exercise? exercise) {
  final url = exercise?.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}

String _duration(Duration duration) {
  final seconds = duration.inSeconds;
  return [
    if (seconds >= 3600) '${seconds ~/ 3600} ч',
    if ((seconds % 3600) ~/ 60 > 0) '${(seconds % 3600) ~/ 60} мин',
    if (seconds % 60 > 0 || seconds < 60) '${seconds % 60} с',
  ].join(' ');
}

String _target(PlannedSet? set) {
  if (set == null) return '—';
  final reps = set.minReps == null
      ? set.maxReps?.toString()
      : set.maxReps != null && set.maxReps != set.minReps
      ? '${set.minReps}–${set.maxReps}'
      : '${set.minReps}';
  final values = [
    if (set.targetWeightKg != null) '${journalNumber(set.targetWeightKg!)} кг',
    if (set.targetDurationSec != null) '${set.targetDurationSec} с',
    if (set.targetDistanceM != null) '${journalNumber(set.targetDistanceM!)} м',
    if (reps != null) reps,
  ];
  return values.isEmpty ? '—' : values.join(' × ');
}

String? _firstValue(WorkoutSetExecution set) {
  if (set.weightKg != null) return journalNumber(set.weightKg!);
  if (set.durationSec != null) return '${set.durationSec} с';
  if (set.distanceM != null) return '${journalNumber(set.distanceM!)} м';
  return null;
}

String? _secondValue(WorkoutSetExecution set) {
  final values = [
    if (set.weightKg != null && set.durationSec != null) '${set.durationSec} с',
    if ((set.weightKg != null || set.durationSec != null) && set.distanceM != null)
      '${journalNumber(set.distanceM!)} м',
    if (set.repetitions != null) '${set.repetitions}',
  ];
  return values.isEmpty ? null : values.join(' · ');
}
