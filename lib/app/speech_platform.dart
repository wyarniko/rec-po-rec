import 'package:rec_po_rec/app/speech_voice.dart';

/// The part of the platform speech engine the app uses: a narrow seam over
/// the `flutter_tts` plugin and the media player, replaced by a fake in
/// tests.
///
/// Every engine call goes to the engine in use, which [useEngine] changes.
abstract interface class SpeechPlatform {
  /// Android packages of the installed engines.
  Future<List<String>> engines();

  /// Names of the installed engines as Android shows them in its speech
  /// settings, by package; empty when the system does not tell.
  Future<Map<String, String>> engineLabels();

  /// Opens the speech settings of Android, where voices are installed.
  Future<void> openSettings();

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

  /// Speaks [text] by the engine itself.
  Future<void> speak(String text);

  /// Stops the engine: what it speaks and what it writes to a file.
  Future<void> stop();

  /// Has the engine write [text], spoken with the language, voice and rate
  /// set, to the WAV file at the absolute [path]; completes once the file
  /// is written. Throws when the engine fails or is busy; an engine that
  /// never answers is left to the caller's time limit.
  Future<void> synthesizeToFile(String text, String path);

  /// Plays the sound file at [path], cutting short one that plays;
  /// completes when it ends or is cut short. Throws when the file does not
  /// play.
  Future<void> playFile(String path);

  /// Cuts short the sound file that plays.
  Future<void> stopFile();
}
