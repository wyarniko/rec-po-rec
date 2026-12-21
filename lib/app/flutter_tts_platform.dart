import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:rec_po_rec/app/speech_platform.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

/// [SpeechPlatform] over the `flutter_tts` plugin and the Android
/// text-to-speech engines; sound files play through `MediaPlayer` in
/// `MainActivity`.
///
/// The plugin writes a file with `TextToSpeech.synthesizeToFile`: the app
/// opens the file and the engine writes a WAV into it. With
/// `awaitSynthCompletion` the plugin answers once the engine is done
/// (`onDone`) and at once with 0 when another file is being written; an
/// engine error comes only to the error handler, which fails the file in
/// progress.
class FlutterTtsPlatform implements SpeechPlatform {
  new([FlutterTts? tts]) : _tts = tts ?? FlutterTts() {
    _tts.setErrorHandler(_failSynthesis);
  }

  /// Android marks a voice whose data is not downloaded with this feature
  /// (`TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED`).
  static const _notInstalled = 'notInstalled';

  /// An engine that does not start in this time is taken as broken.
  static const _engineStart = Duration(seconds: 10);

  /// Channel to `MainActivity`, which reads engine names from Android and
  /// opens its speech settings.
  static const _engineChannel = MethodChannel('rec_po_rec/speech_engines');

  /// Channel to `MainActivity`, which plays sound files.
  static const _playerChannel = MethodChannel('rec_po_rec/speech_player');

  /// What the plugin answers when a file is written.
  static const _written = 1;

  final FlutterTts _tts;

  /// Fails the file being written: the plugin reports an engine error only
  /// to the error handler and never answers the call.
  Completer<Object?>? _synthesisFailure;

  var _awaitsSynthesis = false;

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
  Future<void> openSettings() async {
    await _engineChannel.invokeMethod<void>('openSettings');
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
    _failSynthesis('stopped');
    await _tts.stop();
  }

  @override
  Future<void> synthesizeToFile(String text, String path) async {
    if (!_awaitsSynthesis) {
      await _tts.awaitSynthCompletion(true);
      _awaitsSynthesis = true;
    }
    final failure = Completer<Object?>();
    _synthesisFailure = failure;
    try {
      final answer = await Future.any<Object?>([
        _tts.synthesizeToFile(text, path, true),
        failure.future,
      ]);
      if (answer != _written) {
        throw PlatformException(code: 'synthesizeToFile', message: 'busy');
      }
    } finally {
      if (identical(_synthesisFailure, failure)) _synthesisFailure = null;
    }
  }

  @override
  Future<void> playFile(String path) async {
    await _playerChannel.invokeMethod<void>('play', {'path': path});
  }

  @override
  Future<void> stopFile() async {
    await _playerChannel.invokeMethod<void>('stop');
  }

  /// An engine error or [stop]: fails the file being written, if any. An
  /// error of speaking by the engine itself is not about the file.
  void _failSynthesis(Object? message) {
    final failure = _synthesisFailure;
    if (failure == null || '$message'.contains('(speak)')) return;
    _synthesisFailure = null;
    failure.completeError(
      PlatformException(code: 'synthesizeToFile', message: '$message'),
    );
  }

  /// Installed and offline: the app works without the network.
  static bool _works(Map<Object?, Object?> voice) =>
      voice['network_required'] != '1' &&
      !'${voice['features'] ?? ''}'.split('\t').contains(_notInstalled);
}
