package com.fitai.fitai.watchsync

import com.fitai.fitai.workoutsync.*

object WorkoutTransferMapper {
    fun map(workout: WatchWorkout) = WorkoutTransfer(
        id = workout.id, title = workout.title, status = workout.status,
        scheduledDate = workout.scheduledDate, startedAt = workout.startedAt,
        finishedAt = workout.finishedAt, notes = workout.notes,
        plan = workout.plan.map { exercise ->
            PlannedExerciseTransfer(
                id = exercise.id, exerciseId = exercise.exerciseId, position = exercise.position, notes = exercise.notes,
                sets = exercise.sets.map { set ->
                    PlannedSetTransfer(
                        id = set.id, position = set.position, kind = set.kind, minReps = set.minReps, maxReps = set.maxReps,
                        targetWeightKg = set.targetWeightKg, targetDurationSec = set.targetDurationSec, targetDistanceM = set.targetDistanceM,
                    )
                },
            )
        },
        executions = workout.executions.map { execution ->
            ExerciseExecutionTransfer(
                id = execution.id, plannedExerciseId = execution.plannedExerciseId, actualExerciseId = execution.actualExerciseId,
                outcome = execution.outcome, position = execution.position, notes = execution.notes,
                sets = execution.sets.map { set ->
                    SetExecutionTransfer(
                        id = set.id, plannedSetId = set.plannedSetId,
                        outcome = when (set.outcome) {
                            WatchWorkoutSetOutcome.PERFORMED -> SetOutcomeTransfer.PERFORMED
                            WatchWorkoutSetOutcome.SKIPPED -> SetOutcomeTransfer.SKIPPED
                        },
                        kind = set.kind, position = set.position, repetitions = set.repetitions,
                        weightKg = set.weightKg, durationSec = set.durationSec, distanceM = set.distanceM,
                        startedAtMs = set.startedAtMs, finishedAtMs = set.finishedAtMs,
                    )
                },
            )
        },
    )
}
