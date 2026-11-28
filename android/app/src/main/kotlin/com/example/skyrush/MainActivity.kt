package com.example.skyrush

import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()
    private val activeStreams = mutableSetOf<Int>()
    private var soundEnabled = true

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val pool = SoundPool.Builder()
            .setMaxStreams(8)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            .build()
        soundPool = pool

        val sounds = mapOf(
            "coin" to "assets/audio/coin.wav",
            "power_up" to "assets/audio/power_up.wav",
            "collision" to "assets/audio/collision_smooth.wav",
        )
        val loader = FlutterInjector.instance().flutterLoader()

        sounds.forEach { (name, assetPath) ->
            val key = loader.getLookupKeyForAsset(assetPath)
            val bytes = assets.open(key).use { it.readBytes() }
            val file = File(cacheDir, "skyrush_$name.wav")
            file.writeBytes(bytes)
            soundIds[name] = pool.load(file.absolutePath, 1)
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.skyrush/sound",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    val name = call.argument<String>("name")
                    val soundId = name?.let(soundIds::get)
                    if (soundEnabled && soundId != null) {
                        val streamId = pool.play(soundId, 1f, 1f, 1, 0, 1f)
                        if (streamId != 0) activeStreams.add(streamId)
                    }
                    result.success(null)
                }
                "setEnabled" -> {
                    soundEnabled = call.argument<Boolean>("enabled") ?: true
                    if (!soundEnabled) {
                        activeStreams.forEach(pool::stop)
                        activeStreams.clear()
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }
}
