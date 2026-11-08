package com.fitai.fitai.workoutsync

import com.google.android.gms.wearable.DataMap

const val WORKOUT_START_PATH = "/workout/start"

data class WorkoutTransfer(
    val id: String, val title: String, val status: String,
    val scheduledDate: String?, val startedAt: String?, val finishedAt: String?, val notes: String?,
    val plan: List<PlannedExerciseTransfer>, val executions: List<ExerciseExecutionTransfer>,
)

data class PlannedExerciseTransfer(
    val id: String,
    val exerciseId: String,
    val position: Long,
    val notes: String?,
    val sets: List<PlannedSetTransfer>,
)

data class PlannedSetTransfer(
    val id: String, val position: Long, val kind: String, val minReps: Long?, val maxReps: Long?,
    val targetWeightKg: Double?, val targetDurationSec: Long?, val targetDistanceM: Double?,
)

data class ExerciseExecutionTransfer(
    val id: String,
    val plannedExerciseId: String?,
    val actualExerciseId: String?,
    val outcome: String,
    val position: Long?,
    val notes: String?,
    val sets: List<SetExecutionTransfer>,
)

enum class SetOutcomeTransfer { PERFORMED, SKIPPED }
data class SetExecutionTransfer(
    val id: String,
    val plannedSetId: String?,
    val outcome: SetOutcomeTransfer,
    val kind: String?,
    val position: Long?,
    val repetitions: Long?,
    val weightKg: Double?,
    val durationSec: Long?,
    val distanceM: Double?,
    val startedAtMs: Long? = null,
    val finishedAtMs: Long? = null,
)

object WorkoutTransferDataMap {
    fun encode(workout: WorkoutTransfer): DataMap = DataMap().apply {
        putInt("schemaVersion", 1)
        putString("id", workout.id);
        putString("title", workout.title);
        putString("status", workout.status)
        putNullableString("scheduledDate", workout.scheduledDate); putNullableString("startedAt", workout.startedAt)
        putNullableString("finishedAt", workout.finishedAt); putNullableString("notes", workout.notes)
        putDataMapArrayList("plan", ArrayList(workout.plan.map(::encodeExercise)))
        putDataMapArrayList("executions", ArrayList(workout.executions.map(::encodeExecution)))
    }

    fun decode(map: DataMap): WorkoutTransfer {
        require(map.getInt("schemaVersion") == 1) { "Unsupported workout schema" }
        return WorkoutTransfer(
            map.requiredString("id"),
            map.requiredString("title"),
            map.requiredString("status"),
            map.getString("scheduledDate"),
            map.getString("startedAt"),
            map.getString("finishedAt"),
            map.getString("notes"),
            map.requiredList("plan").map(::decodeExercise),
            map.requiredList("executions").map(::decodeExecution),
        )
    }

    private fun encodeExercise(value: PlannedExerciseTransfer) = DataMap()
        .apply {
            putString("id", value.id);
            putString("exerciseId", value.exerciseId);
            putLong(
                "position",
                value.position
            )
            if (value.notes != null) {
                putString("notes", value.notes);
            }
            putDataMapArrayList("sets", ArrayList(value.sets.map(::encodeSet)))
        }

    private fun decodeExercise(map: DataMap) = PlannedExerciseTransfer(
        map.requiredString("id"),
        map.requiredString("exerciseId"),
        map.requiredLong("position"),
        map.getString("notes"),
        map.requiredList("sets").map(::decodeSet),
    )

    private fun encodeSet(value: PlannedSetTransfer) = DataMap().apply {
        putString("id", value.id); putLong("position", value.position); putString(
        "kind",
        value.kind
    )
        putNullableLong("minReps", value.minReps); putNullableLong("maxReps", value.maxReps)
        putNullableDouble(
            "targetWeightKg",
            value.targetWeightKg
        ); putNullableLong("targetDurationSec", value.targetDurationSec)
        putNullableDouble("targetDistanceM", value.targetDistanceM)
    }

    private fun decodeSet(map: DataMap) = PlannedSetTransfer(
        map.requiredString("id"),
        map.requiredLong("position"),
        map.requiredString("kind"),
        map.nullableLong("minReps"),
        map.nullableLong("maxReps"),
        map.nullableDouble("targetWeightKg"),
        map.nullableLong("targetDurationSec"),
        map.nullableDouble("targetDistanceM"),
    )

    private fun encodeExecution(value: ExerciseExecutionTransfer) = DataMap().apply {
        putString("id", value.id); putNullableString("plannedExerciseId", value.plannedExerciseId)
        putNullableString("actualExerciseId", value.actualExerciseId); putString("outcome", value.outcome)
        putNullableLong("position", value.position); putNullableString("notes", value.notes)
        putDataMapArrayList("sets", ArrayList(value.sets.map(::encodeSetExecution)))
    }

    private fun decodeExecution(map: DataMap) = ExerciseExecutionTransfer(
        map.requiredString("id"),
        map.getString("plannedExerciseId"),
        map.getString("actualExerciseId"),
        map.requiredString("outcome"),
        map.nullableLong("position"),
        map.getString("notes"),
        map.requiredList("sets").map(::decodeSetExecution),
    )

    private fun encodeSetExecution(value: SetExecutionTransfer) = DataMap().apply {
        putString("id", value.id); putNullableString(
        "plannedSetId",
        value.plannedSetId
    ); putString("outcome", value.outcome.name)
        putNullableString("kind", value.kind); putNullableLong("position", value.position); putNullableLong(
        "repetitions",
        value.repetitions
    )
        putNullableDouble("weightKg", value.weightKg); putNullableLong(
        "durationSec",
        value.durationSec
    ); putNullableDouble("distanceM", value.distanceM)
        putNullableLong("startedAtMs", value.startedAtMs)
        putNullableLong("finishedAtMs", value.finishedAtMs)
    }

    private fun decodeSetExecution(map: DataMap) = SetExecutionTransfer(
        map.requiredString("id"),
        map.getString("plannedSetId"),
        SetOutcomeTransfer.valueOf(map.requiredString("outcome")),
        map.getString("kind"),
        map.nullableLong("position"),
        map.nullableLong("repetitions"),
        map.nullableDouble("weightKg"),
        map.nullableLong("durationSec"),
        map.nullableDouble("distanceM"),
        map.nullableLong("startedAtMs"),
        map.nullableLong("finishedAtMs"),
    )

    private fun DataMap.requiredString(key: String): String =
        requireNotNull(getString(key)) { "Missing $key" }

    private fun DataMap.requiredLong(key: String): Long {
        require(containsKey(key)) { "Missing $key" }; return getLong(key)
    }

    private fun DataMap.requiredList(key: String): ArrayList<DataMap> =
        requireNotNull(getDataMapArrayList(key)) { "Missing $key" }

    private fun DataMap.putNullableString(key: String, value: String?) {
        if (value != null) putString(key, value)
    }

    private fun DataMap.putNullableLong(key: String, value: Long?) {
        if (value != null) putLong(key, value)
    }

    private fun DataMap.putNullableDouble(key: String, value: Double?) {
        if (value != null) putDouble(key, value)
    }

    private fun DataMap.nullableLong(key: String): Long? =
        if (containsKey(key)) getLong(key) else null

    private fun DataMap.nullableDouble(key: String): Double? =
        if (containsKey(key)) getDouble(key) else null
}
