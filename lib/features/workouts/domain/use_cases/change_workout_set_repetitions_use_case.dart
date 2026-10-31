class ChangeWorkoutSetRepetitionsUseCase {
  const ChangeWorkoutSetRepetitionsUseCase();

  int execute({required int currentRepetitions, required int delta}) =>
      (currentRepetitions + delta).clamp(0, 100);
}
