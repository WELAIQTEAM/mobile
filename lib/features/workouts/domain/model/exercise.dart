class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.measurementType,
    required this.categoryId,
    required this.muscles,
    this.sourceId,
    this.imageUrl,
    this.description,
    this.warning,
    this.instructionText,
    this.videoUrl,
  });

  final String id;
  final String name;
  final String measurementType;
  final int categoryId;
  final int? sourceId;
  final List<ExerciseMuscle> muscles;
  final String? imageUrl;
  final String? description;
  final String? warning;
  final String? instructionText;
  final String? videoUrl;
}

class ExerciseMuscle {
  const ExerciseMuscle({required this.muscleId, required this.profileKind, required this.displayPercentage});
  final int muscleId;
  final String profileKind;
  final num displayPercentage;
}
