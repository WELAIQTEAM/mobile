import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';

enum ExerciseSort { alphabetical, improved }

abstract interface class AllExercisesViewState {
  ExerciseSort get sort;
  List<ExerciseProgress> get items;
  Set<String> get recordExerciseIds;
  bool get failed;
  bool get loaded;
}

class AllExercisesPresentationViewState implements AllExercisesViewState {
  const AllExercisesPresentationViewState({
    required this.recordExerciseIds,
    this.items = const [],
    this.sort = ExerciseSort.improved,
    this.failed = false,
    this.loaded = false,
  });
  factory AllExercisesPresentationViewState.initial(AllExercisesInitialParams params) =>
      AllExercisesPresentationViewState(recordExerciseIds: params.recordExerciseIds);
  @override
  final ExerciseSort sort;
  @override
  final List<ExerciseProgress> items;
  @override
  final Set<String> recordExerciseIds;
  @override
  final bool failed, loaded;
  AllExercisesPresentationViewState copyWith({
    ExerciseSort? sort,
    Iterable<ExerciseProgress>? items,
    bool? failed,
    bool? loaded,
  }) {
    final order = sort ?? this.sort;
    final rows = items == null && order == this.sort
        ? this.items
        : List<ExerciseProgress>.unmodifiable(
            (items ?? this.items).toList()..sort((a, b) {
              if (order == ExerciseSort.improved) {
                final byGain = (b.change?.percent ?? 0).compareTo(a.change?.percent ?? 0);
                if (byGain != 0) return byGain;
              }
              final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
              return byName == 0 ? a.id.compareTo(b.id) : byName;
            }),
          );
    return AllExercisesPresentationViewState(
      sort: order,
      items: rows,
      failed: failed ?? this.failed,
      loaded: loaded ?? this.loaded,
      recordExerciseIds: recordExerciseIds,
    );
  }
}
