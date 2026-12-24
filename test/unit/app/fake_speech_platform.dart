import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:rec_po_rec/app/speech_platform.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

const google = 'com.google.android.tts';
const rhVoice = 'com.github.olga_yakovleva.rhvoice.android';
const other = 'com.example.tts';

const serbianVoice = SpeechVoice(name: 'sr-test-voice', locale: 'sr-RS');
const latinVoice = SpeechVoice(name: 'sr-latn-voice', locale: 'sr-Latn-RS');
const russianVoice = SpeechVoice(name: 'ru-test-voice', locale: 'ru-RU');

/// A [SpeechPlatform] over fake engines that records what it is asked to do.
class FakeSpeechPlatform implements SpeechPlatform {
  new(this.installed, {this.defaultName}) : current = defaultName;

  final Map<String, FakeEngine> installed;

  final String? defaultName;

  /// The engine in use.
  String? current;

  /// Calls other than queries, in order.
  final calls = <String>[];

  /// Engines started with [useEngine], in order.
  final started = <String>[];

  bool failSpeaking = false;

  bool failListing = false;

  /// [openSettings] throws.
  bool failOpening = false;

  /// [synthesizeToFile] throws.
  bool failSynthesis = false;

  /// [synthesizeToFile] writes a file with no speech in it.
  bool emptySynthesis = false;

  /// When set, [synthesizeToFile] waits for it before writing.
  Completer<void>? synthesisGate;

  /// [playFile] throws.
  bool failPlaying = false;

  /// When set, [playFile] plays until it completes or [stopFile] is called.
  Completer<void>? playGate;

  /// Texts of the files played, in order.
  final played = <String>[];

  /// A file plays: [playGate] holds it.
  var _playing = false;

  FakeEngine get _engine => installed[current] ?? FakeEngine();

  @override
  Future<List<String>> engines() async {
    if (failListing) throw PlatformException(code: 'getEngines');

    return installed.keys.toList();
  }

  /// What [engineLabels] returns.
  Map<String, String> labels = const {};

  @override
  Future<Map<String, String>> engineLabels() async => labels;

  @override
  Future<void> openSettings() async {
    if (failOpening) throw PlatformException(code: 'openSettings');
    calls.add('open settings');
  }

  @override
  Future<String?> defaultEngine() async => defaultName;

  @override
  Future<void> useEngine(String engine) async {
    started.add(engine);
    current = null;
    if (installed[engine]?.broken ?? true) {
      throw PlatformException(code: 'TtsError');
    }
    current = engine;
  }

  @override
  Future<bool> isLanguageAvailable(String language) async =>
      _engine.languages.contains(language);

  @override
  Future<List<SpeechVoice>> voices() async => _engine.voices;

  @override
  Future<void> setLanguage(String language) async =>
      calls.add('language $language');

  @override
  Future<void> setVoice(SpeechVoice voice) async =>
      calls.add('voice ${voice.name}');

  @override
  Future<void> setRate(double rate) async => calls.add('rate $rate');

  @override
  Future<void> speak(String text) async {
    if (failSpeaking) throw PlatformException(code: 'speak');
    calls.add('speak $text on $current');
  }

  @override
  Future<void> stop() async => calls.add('stop');

  /// Writes the [text] into the file, padded to look like speech.
  @override
  Future<void> synthesizeToFile(String text, String path) async {
    calls.add('synthesize $text on $current');
    if (failSynthesis) throw PlatformException(code: 'synthesizeToFile');
    await synthesisGate?.future;
    // A WAV header alone is 44 bytes.
    await File(path).writeAsBytes(
      emptySynthesis
          ? List.filled(44, 0)
          : [...utf8.encode(text), ...List.filled(2000, 0)],
    );
  }

  @override
  Future<void> playFile(String path) async {
    calls.add('play');
    if (failPlaying) throw PlatformException(code: 'play');
    played.add(textOf(path));
    _playing = true;
    await playGate?.future;
    _playing = false;
  }

  @override
  Future<void> stopFile() async {
    calls.add('stop file');
    final gate = playGate;
    if (_playing && gate != null && !gate.isCompleted) gate.complete();
  }

  /// The text written into the sound file at [path].
  static String textOf(String path) {
    final bytes = File(path).readAsBytesSync();

    return utf8.decode(bytes.takeWhile((byte) => byte != 0).toList());
  }
}

/// What one fake engine speaks.
class FakeEngine {
  new({this.languages = const {}, this.voices = const [], this.broken = false});

  /// Language tags for which `isLanguageAvailable` is true.
  Set<String> languages;

  List<SpeechVoice> voices;

  /// Fails to start.
  bool broken;
}
