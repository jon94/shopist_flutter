package com.example.shopist_flutter

import android.os.Handler
import android.os.Looper
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

private const val CRASH_CHANNEL = "com.datadoghq.shopistFlutter.crasher"

class MainActivity: FlutterActivity() {
    lateinit var methodChannel: MethodChannel

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CRASH_CHANNEL)
        methodChannel.setMethodCallHandler { call, result ->
            methodCallHandler(call, result)
        }
    }

    private fun methodCallHandler(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "crash" -> {
                Handler(Looper.getMainLooper()).postDelayed({
                    @Suppress("TooGenericExceptionThrown")
                    throw RuntimeException("Test crash")
                }, 100)
            }
        }

        result.success(null)
    }
}
