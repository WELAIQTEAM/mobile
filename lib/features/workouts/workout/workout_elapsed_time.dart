import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkoutElapsedTime extends StatelessWidget {
  const WorkoutElapsedTime({super.key, required this.viewModel, this.padMinutes = true});

  final WorkoutViewModel viewModel;
  final bool padMinutes;

  @override
  Widget build(BuildContext context) => BlocSelector<WorkoutViewModel, WorkoutViewState, int>(
    bloc: viewModel,
    selector: (state) {
      final start = state.workout?.startedAt;
      if (start == null) return 0;
      final end = state.workout?.finishedAt ?? DateTime.now();
      return end.isBefore(start) ? 0 : end.difference(start).inSeconds;
    },
    builder: (_, seconds) {
      final minutes = (seconds ~/ 60).toString().padLeft(padMinutes ? 2 : 1, '0');
      return Text('$minutes:${(seconds % 60).toString().padLeft(2, '0')}');
    },
  );
}
