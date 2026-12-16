import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout_order_draft.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';

abstract class WorkoutReorderViewState {
  List<List<WorkoutExercise>> get groups;
  String? get splitMessage;
  bool get isSaving;
  bool get canSave;
}

class WorkoutReorderPresentationViewState implements WorkoutReorderViewState {
  WorkoutReorderPresentationViewState({
    required List<List<WorkoutExercise>> groups,
    required List<String> originalIds,
    required this.saveResult,
  }) : draft = WorkoutOrderDraft(groups: groups, originalIds: originalIds);

  const WorkoutReorderPresentationViewState._(this.draft, this.saveResult);

  factory WorkoutReorderPresentationViewState.initial(WorkoutReorderInitialParams params) =>
      WorkoutReorderPresentationViewState._(
        WorkoutOrderDraft.fromExercises(params.exercises),
        const FutureResult.empty(),
      );

  final WorkoutOrderDraft draft;
  final FutureResult<void> saveResult;
  List<String> get originalIds => draft.originalIds;

  @override
  List<List<WorkoutExercise>> get groups => draft.groups;

  @override
  String? get splitMessage {
    final split = draft.splits.lastOrNull;
    if (split == null) return null;
    return split.dissolved
        ? 'Superset ${split.number} split into 2 exercises'
        : 'Exercise split from Superset ${split.number}';
  }

  @override
  bool get isSaving => saveResult.isPending;
  @override
  bool get canSave => !isSaving && draft.hasChanges;

  WorkoutReorderPresentationViewState copyWith({WorkoutOrderDraft? draft, FutureResult<void>? saveResult}) =>
      WorkoutReorderPresentationViewState._(draft ?? this.draft, saveResult ?? this.saveResult);
}
