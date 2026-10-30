import 'package:fitai/features/workouts/domain/model/pending_set.dart';

class CompletionPreview {
  const CompletionPreview({required this.exercises, required this.sets, required this.emptyAdded});
  final List<String> exercises;
  final List<PendingSet> sets;
  final List<String> emptyAdded;
}
