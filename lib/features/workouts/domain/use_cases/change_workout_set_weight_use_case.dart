class ChangeWorkoutSetWeightUseCase {
  const ChangeWorkoutSetWeightUseCase();

  int execute({required int currentWeightKg, required int delta}) =>
      (currentWeightKg + delta).clamp(0, 500);
}
