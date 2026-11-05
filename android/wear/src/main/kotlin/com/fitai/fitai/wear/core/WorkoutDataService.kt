package com.fitai.fitai.wear.core

import android.util.Base64
import android.util.Log
import com.fitai.fitai.workoutsync.WORKOUT_START_PATH
import com.fitai.fitai.workoutsync.WorkoutTransferDataMap
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.WearableListenerService

class WorkoutDataService : WearableListenerService() {
    override fun onDataChanged(events: DataEventBuffer) {
        for (event in events) {
            if (event.type != DataEvent.TYPE_CHANGED || event.dataItem.uri.path != WORKOUT_START_PATH) continue
            try {
                val envelope = DataMapItem.fromDataItem(event.dataItem).dataMap
                val workoutMap = requireNotNull(envelope.getDataMap("workout"))
                WorkoutTransferDataMap.decode(workoutMap)
                val requestId = requireNotNull(envelope.getString("requestId"))
                getSharedPreferences(PREFERENCES, MODE_PRIVATE).edit()
                    .putString(WORKOUT, Base64.encodeToString(workoutMap.toByteArray(), Base64.NO_WRAP))
                    .putString(REQUEST_ID, requestId)
                    .apply()
                Log.i("WorkoutSync", "Workout received and stored on watch; requestId=$requestId")
            } catch (error: RuntimeException) {
                Log.w("WorkoutSync", "Failed to process received workout data item", error)
            }
        }
    }

    companion object {
        const val PREFERENCES = "workout_transfer"
        const val WORKOUT = "workout"
        const val REQUEST_ID = "request_id"
    }
}
