package com.fitai.fitai

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.fitai.fitai.watchsync.WatchSyncHostApi
import com.fitai.fitai.watchsync.WatchSyncHostApiImpl

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        WatchSyncHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, WatchSyncHostApiImpl(applicationContext))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        WatchSyncHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
