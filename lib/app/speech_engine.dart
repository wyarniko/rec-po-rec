import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

/// An installed speech engine and what it can say.
@immutable
class SpeechEngine {
  const new(
    this.name, {
    this.serbianLanguage,
    this.voices = const [],
    this.russianLanguage,
    this.displayName,
  });

  /// Names of well-known engines, for when Android does not give one.
  static const _labels = {
    'com.google.android.tts': 'Google',
    'com.samsung.SMT': 'Samsung',
    'com.github.olga_yakovleva.rhvoice.android': 'RHVoice',
    'com.kursx.tts': 'Tetsy',
  };

  /// Android package of the engine.
  final String name;

  /// The first Serbian language tag the engine speaks, `null` if none.
  final String? serbianLanguage;

  /// Serbian voices installed for the engine.
  final List<SpeechVoice> voices;

  /// The first Russian language tag the engine speaks, `null` if none.
  final String? russianLanguage;

  /// The name Android shows for the engine in its speech settings.
  final String? displayName;

  bool get hasSerbian => serbianLanguage != null || voices.isNotEmpty;

  bool get hasRussian => russianLanguage != null;

  /// The name Android shows, a known name, or else the package name.
  String get label => displayName ?? _labels[name] ?? name;
}
