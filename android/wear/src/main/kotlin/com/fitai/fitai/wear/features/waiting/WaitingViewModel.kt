package com.fitai.fitai.wear.features.waiting

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fitai.fitai.wear.core.PendingWorkoutStart
import com.fitai.fitai.wear.core.WorkoutStartRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn

class WaitingViewModel(private val repository: WorkoutStartRepository) : ViewModel() {
    val pendingStart = repository.pendingStart
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), null)

    fun consumeStart(start: PendingWorkoutStart) = repository.consumeStart(start.requestId)
}
