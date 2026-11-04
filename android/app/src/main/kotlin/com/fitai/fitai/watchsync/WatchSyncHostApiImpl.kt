package com.fitai.fitai.watchsync

import android.content.Context
import com.google.android.gms.tasks.Tasks
import com.google.android.gms.wearable.CapabilityClient
import com.google.android.gms.wearable.Wearable

class WatchSyncHostApiImpl(private val context: Context) : WatchSyncHostApi {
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
