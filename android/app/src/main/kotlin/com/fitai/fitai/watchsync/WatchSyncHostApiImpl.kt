package com.fitai.fitai.watchsync

import android.content.Context
import com.fitai.fitai.workoutsync.WORKOUT_START_PATH
import com.fitai.fitai.workoutsync.WorkoutTransferDataMap
import com.google.android.gms.tasks.Tasks
import com.google.android.gms.wearable.PutDataMapRequest
import java.util.UUID
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.Wearable

class WatchSyncHostApiImpl(private val context: Context) : WatchSyncHostApi {
    override fun startWorkout(workout: WatchWorkout, callback: (Result<Unit>) -> Unit) {
        val request = PutDataMapRequest.create(WORKOUT_START_PATH).apply {
            dataMap.putDataMap("workout", WorkoutTransferDataMap.encode(WorkoutTransferMapper.map(workout)))
            // Force a new data event even if the same workout is started again.
            dataMap.putString("requestId", UUID.randomUUID().toString())
        }.asPutDataRequest().setUrgent()
        Wearable.getDataClient(context).putDataItem(request)
            .addOnSuccessListener { callback(Result.success(Unit)) }
            .addOnFailureListener { callback(Result.failure(FlutterError("workout_sync_failed", "Could not enqueue workout for sync", null))) }
    }

    override fun sendMessage(message: String, callback: (Result<Unit>) -> Unit) {
        Wearable.getCapabilityClient(context)
            .getCapability("fitai_receive_messages", CapabilityClient.FILTER_REACHABLE)
            .addOnSuccessListener { capability ->
                if (capability.nodes.isEmpty()) {
                    callback(Result.failure(FlutterError("no_wear_device", "No reachable watch with FitAI", null)))
                    return@addOnSuccessListener
                }

                val messageClient = Wearable.getMessageClient(context)
                val sends = capability.nodes.map { node ->
                    messageClient.sendMessage(node.id, "/hello", message.toByteArray(Charsets.UTF_8))
                }
                Tasks.whenAll(sends)
                    .addOnSuccessListener { callback(Result.success(Unit)) }
                    .addOnFailureListener { callback(Result.failure(FlutterError("send_failed", "Could not send to all watches", null))) }
            }
            .addOnFailureListener {
                callback(Result.failure(FlutterError("discovery_failed", "Could not find watches", null)))
            }
    }
}
