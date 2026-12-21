package app.recporec.rec_po_rec

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.provider.Settings
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val speechPlayer = SpeechPlayer()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, SPEECH_ENGINES)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "labels" -> result.success(speechEngineLabels())
                    "openSettings" -> {
                        openSpeechSettings()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(messenger, SPEECH_PLAYER).setMethodCallHandler(speechPlayer)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        speechPlayer.release()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /**
     * Names of the installed text-to-speech engines as Android shows them in
     * its speech settings, by package. The speech plugin gives packages only.
     */
    @Suppress("DEPRECATION") // queryIntentServices(Intent, Int) is fine down to API 26.
    private fun speechEngineLabels(): Map<String, String> {
        val manager = packageManager
        val intent = Intent(TextToSpeech.Engine.INTENT_ACTION_TTS_SERVICE)
        return manager.queryIntentServices(intent, PackageManager.GET_META_DATA)
            .associate { it.serviceInfo.packageName to it.loadLabel(manager).toString() }
    }

    /**
     * Opens the text-to-speech settings. Android has no public constant for
     * them, so a system without this screen gets the main settings.
     */
    private fun openSpeechSettings() {
        try {
            startActivity(Intent(SPEECH_SETTINGS))
        } catch (_: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }

    private companion object {
        const val SPEECH_SETTINGS = "com.android.settings.TTS_SETTINGS"
        const val SPEECH_ENGINES = "rec_po_rec/speech_engines"
        const val SPEECH_PLAYER = "rec_po_rec/speech_player"
    }
}

/**
 * Plays synthesized speech from the app's speech cache, one sound at a time.
 *
 * `play` with the `path` of a WAV file answers when the sound ends or gives
 * way to another one or to `stop`, and with an error when the file does not
 * play. `stop` cuts the sound short.
 */
private class SpeechPlayer : MethodChannel.MethodCallHandler {
    private var player: MediaPlayer? = null

    /** The `play` call of [player], answered when its sound is over. */
    private var playing: MethodChannel.Result? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "play" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("play", "No file path", null)
                } else {
                    play(path, result)
                }
            }
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Frees the player when the Flutter engine goes; nobody waits any more. */
    fun release() {
        player?.release()
        player = null
        playing = null
    }

    private fun play(path: String, result: MethodChannel.Result) {
        stop()
        val sound = MediaPlayer()
        player = sound
        playing = result
        sound.setAudioAttributes(SPEECH)
        sound.setOnPreparedListener { if (player === it) it.start() }
        sound.setOnCompletionListener { finish(it, null) }
        sound.setOnErrorListener { failed, what, extra ->
            finish(failed, "MediaPlayer error $what ($extra)")
            true
        }
        try {
            sound.setDataSource(path)
            sound.prepareAsync()
        } catch (error: Exception) {
            finish(sound, error.message ?: error.javaClass.simpleName)
        }
    }

    /** Cuts the sound short; its `play` call answers as if it ended. */
    private fun stop() {
        val sound = player ?: return
        val result = playing
        player = null
        playing = null
        sound.release()
        result?.success(null)
    }

    private fun finish(sound: MediaPlayer, error: String?) {
        if (player !== sound) return
        val result = playing
        player = null
        playing = null
        sound.release()
        if (error == null) {
            result?.success(null)
        } else {
            result?.error("play", error, null)
        }
    }

    private companion object {
        /** Speech on the media stream, like the engines' own speech. */
        val SPEECH: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()
    }
}
