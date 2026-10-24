class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.measurementType,
    this.imageUrl,
    this.description,
    this.warning,
    this.instructionText,
    this.videoUrl,
  });

  final String id;
  final String name;
  final String measurementType;
  final String? imageUrl;
  final String? description;
  final String? warning;
  final String? instructionText;
  final String? videoUrl;
}
