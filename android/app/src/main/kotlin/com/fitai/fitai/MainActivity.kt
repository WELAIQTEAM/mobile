package com.fitai.fitai

import androidx.core.view.doOnPreDraw
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.fitai.fitai.watchsync.WatchSyncHostApi
import com.fitai.fitai.watchsync.WatchSyncHostApiImpl

class MainActivity : FlutterActivity() {
    private var refreshInsetsOnReturn = false

    override fun onStop() {
        refreshInsetsOnReturn = true
        super.onStop()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus && refreshInsetsOnReturn) {
            refreshInsetsOnReturn = false
            val view = findViewById<FlutterView>(FLUTTER_VIEW_ID) ?: return
            view.doOnPreDraw {
                // An interrupted IME animation can leave Flutter using its last animated
                // inset. Deliver the current window metrics after the normal inset pass.
                view.rootWindowInsets?.let { insets -> view.onApplyWindowInsets(insets) }
            }
            view.requestApplyInsets()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        WatchSyncHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, WatchSyncHostApiImpl(applicationContext))
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        WatchSyncHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
