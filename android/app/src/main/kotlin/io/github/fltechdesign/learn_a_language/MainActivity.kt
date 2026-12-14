package io.github.fltechdesign.learn_a_language

import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Freier Speicherplatz für die Paket-Vorabprüfung (Ticket #133).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "availableBytes" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrEmpty()) {
                            result.error("invalid_path", "path fehlt", null)
                            return@setMethodCallHandler
                        }
                        try {
                            result.success(StatFs(path).availableBytes)
                        } catch (e: Exception) {
                            result.error("stat_failed", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private companion object {
        const val STORAGE_CHANNEL = "learn_a_language/storage"
    }
}
