package com.fitai.fitai.wear;

import com.google.android.gms.wearable.MessageEvent;
import com.google.android.gms.wearable.WearableListenerService;
import java.nio.charset.StandardCharsets;

public class WatchMessageService extends WearableListenerService {
    static final String PREFERENCES = "watch_messages";
    static final String LAST_MESSAGE = "last_message";

    @Override
    public void onMessageReceived(MessageEvent event) {
        if (!"/hello".equals(event.getPath())) return;
        String message = new String(event.getData(), StandardCharsets.UTF_8);
        android.content.SharedPreferences preferences = getSharedPreferences(PREFERENCES, MODE_PRIVATE);
        preferences
                .edit().putString(LAST_MESSAGE, message)
                .putLong("message_id", preferences.getLong("message_id", 0L) + 1).apply();
    }
}
