class CatalogMuscle {
  const CatalogMuscle({required this.id, this.parentMuscleId, required this.name});
  final int id;
  final int? parentMuscleId;
  final String name;
}

class CatalogExerciseSummary {
  const CatalogExerciseSummary({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.measurementType,
    this.imgUrl,
  });
  final String id;
  final String name;
  final int categoryId;
  final String measurementType;
  final String? imgUrl;
}

class CatalogExerciseAlternative {
  const CatalogExerciseAlternative({
    required this.id,
    required this.name,
    required this.measurementType,
    required this.position,
    this.imageUrl,
    this.primaryMuscle,
    this.categoryId,
    this.categoryName,
    this.equipment,
  });
  final String id;
  final String name;
  final String measurementType;
  final int position;
  final String? imageUrl, primaryMuscle, categoryName, equipment;
  final int? categoryId;
  String get subtitle => [primaryMuscle ?? categoryName, equipment].nonNulls.toSet().join(' · ');
}

class CatalogCategory {
  const CatalogCategory({required this.id, this.parentCategoryId, required this.name});
  final int id;
  final int? parentCategoryId;
  final String name;
}
