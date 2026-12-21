package com.bonovela.app.bonovela

import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The reader turns this on: screenshots and screen recordings of the
        // chapter come out black (anti-plagiarism).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "bonovela/screen_guard").setMethodCallHandler { call, result ->
            when (call.method) {
                "protect" -> {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(null)
                }
                "release" -> {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(null)
                }
                "isCaptured" -> result.success(false)
                else -> result.notImplemented()
            }
        }
    }
}
