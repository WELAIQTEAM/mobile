sealed class ChangeWorkoutSetInputResult {
  const ChangeWorkoutSetInputResult();
}

class ChangedPlannedWorkoutSetInput extends ChangeWorkoutSetInputResult {
  const ChangedPlannedWorkoutSetInput({
    required this.inputs,
  });

  final Map<String, ({int? weight, int? repetitions})> inputs;
}

class ChangedExtraWorkoutSetInput extends ChangeWorkoutSetInputResult {
  const ChangedExtraWorkoutSetInput({required this.inputs});

  final Map<String, List<({int id, int weight, int repetitions})>> inputs;
}
