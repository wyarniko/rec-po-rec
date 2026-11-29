import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:rec_po_rec/app/speech_platform.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

/// [SpeechPlatform] over the `flutter_tts` plugin and the Android
/// text-to-speech engines.
class FlutterTtsPlatform implements SpeechPlatform {
  new([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  /// Android marks a voice whose data is not downloaded with this feature
  /// (`TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED`).
  static const _notInstalled = 'notInstalled';

  /// An engine that does not start in this time is taken as broken.
  static const _engineStart = Duration(seconds: 10);

  /// Channel to `MainActivity`, which reads engine names from Android.
  static const _engineChannel = MethodChannel('rec_po_rec/speech_engines');

  final FlutterTts _tts;

  @override
  Future<List<String>> engines() async {
    final Object? raw = await _tts.getEngines;
    if (raw is! List<Object?>) return const [];

    return [
      for (final name in raw)
        if (name is String) name,
    ];
  }

  @override
  Future<Map<String, String>> engineLabels() async {
    try {
      final raw = await _engineChannel.invokeMapMethod<String, String>(
        'labels',
      );

      return raw ?? const {};
    } on Object catch (error) {
      debugPrint('Speech engine names are not available: $error');

      return const {};
    }
  }

  @override
  Future<String?> defaultEngine() async {
    final Object? name = await _tts.getDefaultEngine;

    return name is String ? name : null;
  }

  @override
  Future<void> useEngine(String engine) async {
    await _tts.setEngine(engine).timeout(_engineStart);
  }

  @override
  Future<bool> isLanguageAvailable(String language) async {
    final Object? available = await _tts.isLanguageAvailable(language);

    return available is bool && available;
  }

  @override
  Future<List<SpeechVoice>> voices() async {
    final Object? raw = await _tts.getVoices;
    if (raw is! List<Object?>) return const [];

    return [
      for (final voice in raw)
        if (voice is Map<Object?, Object?> && _works(voice))
          SpeechVoice(name: '${voice['name']}', locale: '${voice['locale']}'),
    ];
  }

  @override
  Future<void> setLanguage(String language) async {
    await _tts.setLanguage(language);
  }

  @override
  Future<void> setVoice(SpeechVoice voice) async {
    await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
  }

  @override
  Future<void> setRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  @override
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  /// Installed and offline: the app works without the network.
  static bool _works(Map<Object?, Object?> voice) =>
      voice['network_required'] != '1' &&
      !'${voice['features'] ?? ''}'.split('\t').contains(_notInstalled);
}
