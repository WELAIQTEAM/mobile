package com.fitai.fitai.wear.features.workout

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fitai.fitai.workoutsync.PlannedExerciseTransfer
import com.fitai.fitai.workoutsync.PlannedSetTransfer
import com.fitai.fitai.workoutsync.SetExecutionTransfer
import com.fitai.fitai.workoutsync.SetOutcomeTransfer
import com.fitai.fitai.workoutsync.WorkoutTransfer
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class WorkoutSet(val exercise: PlannedExerciseTransfer, val set: PlannedSetTransfer, val number: Int, val total: Int)
data class WorkoutSummary(val plannedExerciseId: String, val exercise: String, val details: List<String>)
data class WorkoutViewState(
    val title: String = "",
    val current: WorkoutSet? = null,
    val weight: Double? = null,
    val repetitions: Long? = null,
    val duration: Long? = null,
    val distance: Double? = null,
    val restSeconds: Int = 0,
    val logged: String = "",
    val summary: List<WorkoutSummary> = emptyList(),
)

class WorkoutViewModel : ViewModel() {
    private val mutableState = MutableStateFlow(WorkoutViewState())
    val state = mutableState.asStateFlow()
    private var timer: Job? = null
    private var remaining = emptyList<WorkoutSet>()

    fun start(workout: WorkoutTransfer): Boolean {
        reset()
        val executed = workout.executions.flatMap { it.sets }.mapNotNull { it.plannedSetId }.toSet()
        val exercises = workout.plan.sortedBy { it.position }
        remaining = exercises.flatMap { exercise ->
            val sets = exercise.sets.sortedBy { it.position }
            sets.mapIndexed { index, set -> WorkoutSet(exercise, set, index + 1, sets.size) }
                .filterNot { it.set.id in executed }
        }
        val summary = exercises.mapNotNull { exercise ->
            val details = workout.executions.filter { it.plannedExerciseId == exercise.id }
                .flatMap { it.sets }.map(::executionDescription)
            if (details.isEmpty()) null else WorkoutSummary(exercise.id, exercise.exerciseId, details)
        }
        mutableState.value = WorkoutViewState(title = workout.title, summary = summary)
        loadCurrent()
        return remaining.isNotEmpty()
    }

    private fun loadCurrent() {
        val current = remaining.firstOrNull()
        val set = current?.set
        mutableState.update { it.copy(
            current = current,
            weight = set?.targetWeightKg,
            repetitions = set?.minReps ?: set?.maxReps,
            duration = set?.targetDurationSec,
            distance = set?.targetDistanceM,
        ) }
    }

    fun changeWeight(delta: Int) = mutableState.update { it.copy(weight = it.weight?.let { value -> (value + delta).coerceAtLeast(0.0) }) }
    fun changeRepetitions(delta: Int) = mutableState.update { it.copy(repetitions = it.repetitions?.let { value -> (value + delta).coerceAtLeast(0) }) }
    fun changeDuration(delta: Int) = mutableState.update { it.copy(duration = it.duration?.let { value -> (value + delta).coerceAtLeast(0) }) }
    fun changeDistance(delta: Int) = mutableState.update { it.copy(distance = it.distance?.let { value -> (value + delta).coerceAtLeast(0.0) }) }

    fun logSet(): Boolean {
        val state = mutableState.value
        val current = state.current ?: return false
        val detail = measurementDescription(state.weight, state.repetitions, state.duration, state.distance).ifEmpty { "Выполнено" }
        val existing = state.summary.indexOfFirst { it.plannedExerciseId == current.exercise.id }
        val summary = state.summary.toMutableList()
        if (existing < 0) summary.add(WorkoutSummary(current.exercise.id, current.exercise.exerciseId, listOf(detail)))
        else summary[existing] = summary[existing].copy(details = summary[existing].details + detail)
        remaining = remaining.drop(1)
        mutableState.update { it.copy(logged = detail, summary = summary, restSeconds = 0) }
        return remaining.isNotEmpty()
    }

    fun startTimer() {
        timer?.cancel()
        timer = viewModelScope.launch {
            while (true) {
                delay(1_000)
                mutableState.update { it.copy(restSeconds = it.restSeconds + 1) }
            }
        }
    }
    fun nextSet() { stopTimer(); loadCurrent() }
    fun stopTimer() { timer?.cancel(); timer = null }
    fun reset() { stopTimer(); remaining = emptyList(); mutableState.value = WorkoutViewState() }
}

private fun executionDescription(set: SetExecutionTransfer): String =
    if (set.outcome == SetOutcomeTransfer.SKIPPED) "Пропущено"
    else measurementDescription(set.weightKg, set.repetitions, set.durationSec, set.distanceM).ifEmpty { "Выполнено" }

private fun measurementDescription(weight: Double?, repetitions: Long?, duration: Long?, distance: Double?): String =
    listOfNotNull(weight?.let { "${formatNumber(it)} кг" }, repetitions?.let { "$it повт." },
        duration?.let { "$it с" }, distance?.let { "${formatNumber(it)} м" }).joinToString(" · ")

fun formatNumber(value: Double): String = if (value % 1.0 == 0.0) value.toLong().toString() else value.toString()
