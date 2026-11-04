package com.fitai.fitai.wear.di

import com.fitai.fitai.wear.core.WatchWorkoutStartRepository
import com.fitai.fitai.wear.core.WorkoutStartRepository
import com.fitai.fitai.wear.features.waiting.WaitingViewModel
import com.fitai.fitai.wear.features.workout.WorkoutViewModel
import org.koin.android.ext.koin.androidContext
import org.koin.core.module.dsl.viewModel
import org.koin.dsl.module

val wearModule = module {
    single<WorkoutStartRepository> { WatchWorkoutStartRepository(androidContext()) }
    viewModel { WaitingViewModel(get()) }
    viewModel { WorkoutViewModel() }
}
