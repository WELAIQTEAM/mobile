package com.fitai.fitai.wear.core

import android.content.Context
import android.content.SharedPreferences
import android.util.Base64
import com.fitai.fitai.workoutsync.WorkoutTransfer
import com.fitai.fitai.workoutsync.WorkoutTransferDataMap
import com.google.android.gms.wearable.DataMap
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow

interface WorkoutStartRepository {
    val latestWorkout: Flow<WorkoutTransfer?>
    val hasPendingStart: Flow<Boolean>
    fun consumeStart()
}

class WatchWorkoutStartRepository(context: Context) : WorkoutStartRepository {
    private val preferences = context.getSharedPreferences("watch_messages", Context.MODE_PRIVATE)
    private val workoutPreferences = context.getSharedPreferences(WorkoutDataService.PREFERENCES, Context.MODE_PRIVATE)

    override val latestWorkout: Flow<WorkoutTransfer?> = callbackFlow {
        fun publish() {
            val encoded = workoutPreferences.getString(WorkoutDataService.WORKOUT, null)
            val workout = encoded?.let {
                runCatching { WorkoutTransferDataMap.decode(DataMap.fromByteArray(Base64.decode(it, Base64.NO_WRAP))) }.getOrNull()
            }
            trySend(workout)
        }
        val listener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
            if (key == WorkoutDataService.WORKOUT) publish()
        }
        workoutPreferences.registerOnSharedPreferenceChangeListener(listener)
        publish()
        awaitClose { workoutPreferences.unregisterOnSharedPreferenceChangeListener(listener) }
    }

    override val hasPendingStart: Flow<Boolean> = callbackFlow {
        fun publish() {
            trySend(preferences.getLong("message_id", 0L) != preferences.getLong("consumed_id", 0L))
        }
        val listener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
            if (key == "message_id" || key == "consumed_id") publish()
        }
        preferences.registerOnSharedPreferenceChangeListener(listener)
        publish()
        awaitClose { preferences.unregisterOnSharedPreferenceChangeListener(listener) }
    }

    override fun consumeStart() {
        preferences.edit().putLong("consumed_id", preferences.getLong("message_id", 0L)).apply()
    }
}
