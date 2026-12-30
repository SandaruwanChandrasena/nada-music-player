package com.sandaruwan.musicplayer

import android.content.Intent
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * The bridge between Flutter (Dart) and Kotlin.
 *
 * Dart calls the method "getSongs" on the channel below.
 * Kotlin reads the songs and sends the list back.
 * "shareText" opens Android's share list.
 */
class MainActivity : AudioServiceActivity() {

    // This name must be the same in Dart (Part 1D).
    private val channelName = "com.sandaruwan.musicplayer/media_store"

    // Reading songs can be slow. We do it off the main thread
    // so the screen does not freeze.
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val reader = MediaStoreReader(applicationContext)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSongs" -> executor.execute {
                        try {
                            val songs = reader.getSongs()
                            runOnUiThread { result.success(songs) }
                        } catch (e: SecurityException) {
                            runOnUiThread {
                                result.error("PERMISSION_DENIED", e.message, null)
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("READ_FAILED", e.message, null)
                            }
                        }
                    }

                    "shareText" -> {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                        }
                        startActivity(Intent.createChooser(send, "Share song"))
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}