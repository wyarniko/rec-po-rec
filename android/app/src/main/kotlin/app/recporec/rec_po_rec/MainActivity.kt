package app.recporec.rec_po_rec

import android.content.Intent
import android.content.pm.PackageManager
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SPEECH_ENGINES)
            .setMethodCallHandler { call, result ->
                if (call.method == "labels") {
                    result.success(speechEngineLabels())
                } else {
                    result.notImplemented()
                }
            }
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

    private companion object {
        const val SPEECH_ENGINES = "rec_po_rec/speech_engines"
    }
}
