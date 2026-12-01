import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkoutElapsedTime extends StatelessWidget {
  const WorkoutElapsedTime({super.key, required this.viewModel, this.padMinutes = true});

  final WorkoutViewModel viewModel;
  final bool padMinutes;

  @override
  Widget build(BuildContext context) => BlocSelector<WorkoutViewModel, WorkoutViewState, String>(
    bloc: viewModel,
    selector: (state) => state.elapsedLabel(padMinutes: padMinutes),
    builder: (_, label) => Text(label),
  );
}
