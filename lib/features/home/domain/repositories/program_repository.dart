import 'package:dartz/dartz.dart';

import 'package:fitai/features/home/domain/model/failures/activate_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/create_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/get_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/failures/replace_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/set_program_schedule_failure.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/workouts/domain/model/failures/load_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/failures/save_workout_template_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';

abstract interface class ProgramRepository {
  Future<Either<ListProgramsFailure, List<TrainingProgram>>> list({String? status});

  Future<Either<ListProgramsFailure, List<TrainingProgram>>> byAuthor(String provider);

  Future<Either<GetProgramFailure, TrainingProgram>> get(String id);

  Future<Either<CreateProgramFailure, TrainingProgram>> create({
    required String title,
    required int durationWeeks,
    List<ProgramPhase>? phases,
  });

  Future<Either<ActivateProgramFailure, TrainingProgram>> activate(String id);

  Future<Either<ReplaceProgramFailure, ({String oldProgramId, String newProgramId})>> replace(
    String id, {
    required String replacementProgramId,
    required String idempotencyKey,
  });

  Future<Either<LoadHomeFailure, TemplatePreview>> preview(String programId, DateTime date);

  Future<Either<LoadWorkoutTemplateFailure, WorkoutTemplate>> template(String programId, String templateId);

  Future<Either<SaveWorkoutTemplateFailure, WorkoutTemplate>> saveTemplate(
    String programId, {
    String? templateId,
    required String title,
    required List<PlannedExercise> exercises,
  });

  Future<Either<SetProgramScheduleFailure, ProgramSchedule>> setSchedule(
    String programId,
    List<int> weekdays,
    List<String> templateIds,
  );
}
