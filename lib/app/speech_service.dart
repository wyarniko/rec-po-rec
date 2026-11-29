import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/speech_engine.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

export 'package:rec_po_rec/app/speech_engine.dart';
export 'package:rec_po_rec/app/speech_voice.dart';

/// Speaks Serbian words and examples with a speech engine of the device.
///
/// Every installed engine is asked for a Serbian voice. If none has one,
/// [isAvailable] is `false` and the speak buttons are hidden
/// (`docs/product/dictionary.md`, «Озвучка») unless the Russian voice
/// fallback is on.
abstract interface class SpeechService implements Listenable {
  /// Serbian text can be spoken: with a Serbian voice or, as a fallback,
  /// with a Russian one.
  bool get isAvailable;

  /// Serbian voices of the [engine] in use.
  List<SpeechVoice> get voices;

  /// Installed engines, the default one first; empty until they are
  /// looked through.
  List<SpeechEngine> get engines;

  /// The engine that speaks, `null` when nothing can speak.
  SpeechEngine? get engine;

  /// No engine has a Serbian voice, and a Russian voice reads instead.
  bool get readsWithRussianVoice;

  /// Applies the speech settings: the engine chosen by the user (`null` —
  /// the first one with a Serbian voice) and whether a Russian voice reads
  /// when no engine has a Serbian one.
  Future<void> configure({String? engine, bool russianVoiceFallback});

  /// Looks through the engines again, for a voice installed meanwhile.
  Future<void> rescan();

  /// Speaks [latin] Serbian text.
  Future<void> speak(String latin, {double rate, String? voiceName});

  Future<void> stop();
}

/// No speech: used in tests and when the engine fails.
class SilentSpeechService extends ChangeNotifier implements SpeechService {
  @override
  bool get isAvailable => false;

  @override
  List<SpeechVoice> get voices => const [];

  @override
  List<SpeechEngine> get engines => const [];

  @override
  SpeechEngine? get engine => null;

  @override
  bool get readsWithRussianVoice => false;

  @override
  Future<void> configure({String? engine, bool russianVoiceFallback = false}) =>
      Future.value();

  @override
  Future<void> rescan() => Future.value();

  @override
  Future<void> speak(String latin, {double rate = 0.5, String? voiceName}) =>
      Future.value();

  @override
  Future<void> stop() => Future.value();
}
