import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_details.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';

abstract interface class ExerciseViewerViewState {
  Exercise? get exercise;
  String get caption;
  List<VideoExerciseChip> get chips;
  bool get technique;
  ExerciseViewerViewState copyWith({required bool technique});
}

class ExerciseViewerPresentationViewState implements ExerciseViewerViewState {
  const ExerciseViewerPresentationViewState._(this.exercise, this.caption, this.chips, this.technique);
  factory ExerciseViewerPresentationViewState.initial(ExerciseViewerInitialParams params) {
    final item = params.item;
    final group = params.group;
    final sets = item?.planned.sessionSets.length ?? 0;
    final number = group?.number;
    final round = sets == 0 ? 0 : params.setIndex.clamp(0, sets - 1);
    final caption = [
      if (number != null) 'Superset $number',
      if (sets > 0) '${number == null ? 'Set' : 'Round'} ${round + 1} of $sets',
    ].join(' · ');
    return ExerciseViewerPresentationViewState._(
      item?.exercise,
      caption,
      List.unmodifiable([
        if (group != null && number != null)
          for (final (index, entry) in group.exercises.indexed)
            videoExerciseChip(
              number,
              index,
              entry.exercise.name,
              videoSetTarget(entry.planned.sessionSets.elementAtOrNull(round)),
              entry.planned.id == item?.planned.id,
            ),
      ]),
      false,
    );
  }
  @override
  final Exercise? exercise;
  @override
  final String caption;
  @override
  final List<VideoExerciseChip> chips;
  @override
  final bool technique;
  @override
  ExerciseViewerPresentationViewState copyWith({required bool technique}) =>
      ExerciseViewerPresentationViewState._(exercise, caption, chips, technique);
}
