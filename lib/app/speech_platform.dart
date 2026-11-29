import 'package:rec_po_rec/app/speech_voice.dart';

/// The part of the platform speech engine the app uses: a narrow seam over
/// the `flutter_tts` plugin, replaced by a fake in tests.
///
/// Every call goes to the engine in use, which [useEngine] changes.
abstract interface class SpeechPlatform {
  /// Android packages of the installed engines.
  Future<List<String>> engines();

  /// Names of the installed engines as Android shows them in its speech
  /// settings, by package; empty when the system does not tell.
  Future<Map<String, String>> engineLabels();

  /// Package of the engine the system uses by default, `null` if unknown.
  Future<String?> defaultEngine();

  /// Starts [engine]; completes when it is ready to speak.
  Future<void> useEngine(String engine);

  /// Whether the engine speaks [language], a BCP 47 tag, without
  /// downloading anything.
  Future<bool> isLanguageAvailable(String language);

  /// Voices of the engine that are installed and work offline.
  Future<List<SpeechVoice>> voices();

  Future<void> setLanguage(String language);

  Future<void> setVoice(SpeechVoice voice);

  /// Speech rate, 0.0–1.0; 0.5 is normal.
  Future<void> setRate(double rate);

  Future<void> speak(String text);

  Future<void> stop();
}
