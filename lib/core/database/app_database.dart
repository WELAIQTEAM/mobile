import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:fitai/core/database/tables/workout_set_drafts_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [WorkoutSetDraftsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'fitai'));

  @override
  int get schemaVersion => 1;
}
