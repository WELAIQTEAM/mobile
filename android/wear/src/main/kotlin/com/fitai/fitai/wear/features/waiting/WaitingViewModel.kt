package com.fitai.fitai.wear.features.waiting

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.fitai.fitai.wear.core.WorkoutStartRepository
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn

data class WaitingViewState(val workoutReady: Boolean = false)

class WaitingViewModel(private val repository: WorkoutStartRepository) : ViewModel() {
    val state = repository.hasPendingStart.map { WaitingViewState(it) }
        .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), WaitingViewState())

    fun consumeStart() = repository.consumeStart()
}
