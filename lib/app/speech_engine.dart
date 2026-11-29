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
  });

  /// Names of well-known engines; the plugin gives only package names.
  static const _labels = {
    'com.google.android.tts': 'Google',
    'com.samsung.SMT': 'Samsung',
    'com.github.olga_yakovleva.rhvoice.android': 'RHVoice',
  };

  /// Android package of the engine.
  final String name;

  /// The first Serbian language tag the engine speaks, `null` if none.
  final String? serbianLanguage;

  /// Serbian voices installed for the engine.
  final List<SpeechVoice> voices;

  /// The first Russian language tag the engine speaks, `null` if none.
  final String? russianLanguage;

  bool get hasSerbian => serbianLanguage != null || voices.isNotEmpty;

  bool get hasRussian => russianLanguage != null;

  /// A human-readable name where known, otherwise the package name.
  String get label => _labels[name] ?? name;
}
