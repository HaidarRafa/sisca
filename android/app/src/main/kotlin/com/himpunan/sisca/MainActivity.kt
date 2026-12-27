package com.himpunan.sisca

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sisca/external-links")
            .setMethodCallHandler { call, result ->
                if (call.method != "openUrl") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val rawUrl = call.arguments as? String
                val uri = rawUrl?.let(Uri::parse)
                if (uri == null || uri.scheme !in setOf("https", "http")) {
                    result.error("invalid_url", "Tautan tidak valid.", null)
                    return@setMethodCallHandler
                }

                try {
                    startActivity(Intent(Intent.ACTION_VIEW, uri))
                    result.success(null)
                } catch (_: Exception) {
                    result.error("cannot_open_url", "Tautan tidak dapat dibuka.", null)
                }
            }
    }
}
