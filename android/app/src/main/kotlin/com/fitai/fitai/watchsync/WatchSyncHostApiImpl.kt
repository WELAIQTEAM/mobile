package com.fitai.fitai.watchsync

import android.content.Context
import android.util.Log
import com.fitai.fitai.workoutsync.WORKOUT_START_PATH
import com.fitai.fitai.workoutsync.WorkoutTransferDataMap
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import java.util.UUID

class WatchSyncHostApiImpl(private val context: Context) : WatchSyncHostApi {
    override fun startWorkout(workout: WatchWorkout, callback: (Result<Unit>) -> Unit) {
        val requestId = UUID.randomUUID().toString()
        val request = PutDataMapRequest.create(WORKOUT_START_PATH).apply {
            dataMap.putDataMap("workout", WorkoutTransferDataMap.encode(WorkoutTransferMapper.map(workout)))
            // Force a new data event even if the same workout is started again.
            dataMap.putString("requestId", requestId)
        }.asPutDataRequest().setUrgent()
        Wearable.getDataClient(context).putDataItem(request)
            .addOnSuccessListener {
                Log.i("WorkoutSync", "Workout accepted by Data Layer for sync; requestId=$requestId")
                callback(Result.success(Unit))
            }
            .addOnFailureListener { error ->
                Log.e("WorkoutSync", "Failed to enqueue workout for sync; requestId=$requestId", error)
                callback(Result.failure(FlutterError("workout_sync_failed", "Could not enqueue workout for sync", null)))
            }
    }
}
