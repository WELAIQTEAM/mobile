package com.fitai.fitai.wear.features.workout

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class WorkoutViewState(
    val weight: Int = 80,
    val repetitions: Int = 7,
    val set: Int = 1,
    val loggedWeight: Int = 80,
    val loggedRepetitions: Int = 7,
    val restSeconds: Int = 72,
)

class WorkoutViewModel : ViewModel() {
    private val mutableState = MutableStateFlow(WorkoutViewState())
    val state = mutableState.asStateFlow()
    private var timer: Job? = null

    fun changeWeight(delta: Int) = mutableState.update { it.copy(weight = (it.weight + delta).coerceAtLeast(0)) }
    fun changeRepetitions(delta: Int) = mutableState.update { it.copy(repetitions = (it.repetitions + delta).coerceAtLeast(0)) }
    fun logSet() { mutableState.update { it.copy(loggedWeight = it.weight, loggedRepetitions = it.repetitions, restSeconds = 72) } }
    fun addRest() { mutableState.update { it.copy(restSeconds = it.restSeconds + 30) } }
    fun startTimer(onFinished: () -> Unit) {
        timer?.cancel()
        timer = viewModelScope.launch {
            while (mutableState.value.restSeconds > 0) {
                delay(1_000)
                mutableState.update { it.copy(restSeconds = (it.restSeconds - 1).coerceAtLeast(0)) }
            }
            onFinished()
        }
    }
    fun nextSet() { timer?.cancel(); mutableState.update { it.copy(set = it.set + 1) } }
    fun stopTimer() { timer?.cancel() }
    fun reset() { timer?.cancel(); mutableState.value = WorkoutViewState() }
}
