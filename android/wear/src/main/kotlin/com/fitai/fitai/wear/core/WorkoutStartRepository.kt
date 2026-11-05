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

data class PendingWorkoutStart(val requestId: String, val workout: WorkoutTransfer)

interface WorkoutStartRepository {
    val pendingStart: Flow<PendingWorkoutStart?>
    fun consumeStart(requestId: String)
}

class WatchWorkoutStartRepository(context: Context) : WorkoutStartRepository {
    private val preferences = context.getSharedPreferences(WorkoutDataService.PREFERENCES, Context.MODE_PRIVATE)

    override val pendingStart: Flow<PendingWorkoutStart?> = callbackFlow {
        fun publish() {
            val requestId = preferences.getString(WorkoutDataService.REQUEST_ID, null)
            val encoded = preferences.getString(WorkoutDataService.WORKOUT, null)
            val workout = encoded?.let {
                runCatching { WorkoutTransferDataMap.decode(DataMap.fromByteArray(Base64.decode(it, Base64.NO_WRAP))) }.getOrNull()
            }
            val consumedId = preferences.getString(CONSUMED_REQUEST_ID, null)
            trySend(if (requestId != null && requestId != consumedId && workout != null) PendingWorkoutStart(requestId, workout) else null)
        }
        val listener = SharedPreferences.OnSharedPreferenceChangeListener { _, key ->
            if (key == WorkoutDataService.REQUEST_ID || key == WorkoutDataService.WORKOUT || key == CONSUMED_REQUEST_ID) publish()
        }
        preferences.registerOnSharedPreferenceChangeListener(listener)
        publish()
        awaitClose { preferences.unregisterOnSharedPreferenceChangeListener(listener) }
    }

    override fun consumeStart(requestId: String) {
        preferences.edit().putString(CONSUMED_REQUEST_ID, requestId).apply()
    }

    private companion object {
        const val CONSUMED_REQUEST_ID = "consumed_request_id"
    }
}
