package com.fitai.fitai.wear.core

import android.content.Context
import android.content.SharedPreferences
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow

interface WorkoutStartRepository {
    val hasPendingStart: Flow<Boolean>
    fun consumeStart()
}

class WatchWorkoutStartRepository(context: Context) : WorkoutStartRepository {
    private val preferences = context.getSharedPreferences("watch_messages", Context.MODE_PRIVATE)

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
