package com.fitai.fitai.wear

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.wear.compose.material.MaterialTheme
import androidx.wear.compose.navigation.SwipeDismissableNavHost
import androidx.wear.compose.navigation.composable
import androidx.wear.compose.navigation.rememberSwipeDismissableNavController
import com.fitai.fitai.wear.features.waiting.WaitingScreen
import com.fitai.fitai.wear.features.waiting.WaitingViewModel
import com.fitai.fitai.wear.features.workout.FinishedScreen
import com.fitai.fitai.wear.features.workout.RestScreen
import com.fitai.fitai.wear.features.workout.WorkoutScreen
import com.fitai.fitai.wear.features.workout.WorkoutViewModel
import org.koin.androidx.compose.koinViewModel

private const val WAITING = "waiting"
private const val WORKOUT = "workout"
private const val REST = "rest"
private const val FINISHED = "finished"

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                val nav = rememberSwipeDismissableNavController()
                val waiting: WaitingViewModel = koinViewModel()
                val workout: WorkoutViewModel = koinViewModel()
                val waitingState by waiting.state.collectAsStateWithLifecycle()
                val workoutState by workout.state.collectAsStateWithLifecycle()

                SwipeDismissableNavHost(navController = nav, startDestination = WAITING) {
                    composable(WAITING) {
                        LaunchedEffect(waitingState.workoutReady) {
                            if (waitingState.workoutReady) {
                                workout.reset()
                                nav.navigate(WORKOUT) { popUpTo(WAITING) { inclusive = true } }
                                waiting.consumeStart()
                            }
                        }
                        WaitingScreen()
                    }
                    composable(WORKOUT) {
                        WorkoutScreen(workoutState, workout::changeWeight, workout::changeRepetitions) {
                            workout.logSet()
                            if (workoutState.set >= 4) {
                                nav.navigate(FINISHED) { popUpTo(WORKOUT) { inclusive = true } }
                            } else {
                                nav.navigate(REST)
                            }
                        }
                    }
                    composable(REST) {
                        val next = {
                            workout.nextSet()
                            nav.popBackStack()
                            Unit
                        }
                        DisposableEffect(Unit) {
                            workout.startTimer(next)
                            onDispose { workout.stopTimer() }
                        }
                        RestScreen(workoutState, workout::addRest, next)
                    }
                    composable(FINISHED) {
                        FinishedScreen {
                            workout.reset()
                            nav.navigate(WAITING) { popUpTo(FINISHED) { inclusive = true } }
                        }
                    }
                }
            }
        }
    }
}
