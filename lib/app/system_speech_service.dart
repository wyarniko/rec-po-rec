import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/flutter_tts_platform.dart';
import 'package:rec_po_rec/app/russian_voice_text.dart';
import 'package:rec_po_rec/app/speech_choice.dart';
import 'package:rec_po_rec/app/speech_platform.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Speech through the text-to-speech engines installed on the device.
///
/// Every engine is asked for a Serbian voice, the default engine first; the
/// one chosen in the settings speaks if it has one, otherwise the first that
/// has. Without a Serbian voice anywhere a Russian voice can read instead
/// ([configure]). The engines are looked through again when the app comes
/// back from the background, since a voice may have been installed
/// meanwhile. Engine errors are logged and leave [isAvailable] `false`.
class SystemSpeechService extends ChangeNotifier
    with WidgetsBindingObserver
    implements SpeechService {
  new({SpeechPlatform? platform})
    : _platform = platform ?? FlutterTtsPlatform();

  static const _serbianLanguages = ['sr-RS', 'sr-Latn-RS', 'sr-Cyrl-RS', 'sr'];

  static const _russianLanguages = ['ru-RU', 'ru'];

  static const Set<AppLifecycleState> _background = {
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  };

  final SpeechPlatform _platform;

  var _engines = const <SpeechEngine>[];
  SpeechChoice? _choice;

  /// The engine [_platform] speaks with now, `null` when unknown.
  String? _bound;

  /// Names of the engines as Android shows them, by package.
  var _labels = const <String, String>{};

  String? _preferred;
  var _russianVoiceFallback = false;

  /// Platform calls run one after another, since a scan switches engines.
  Future<void> _queue = Future.value();

  var _watching = false;
  var _inBackground = false;
  var _disposed = false;

  @override
  bool get isAvailable => _choice != null;

  @override
  List<SpeechVoice> get voices {
    final choice = _choice;

    return choice == null || choice.russianVoice
        ? const []
        : choice.engine.voices;
  }

  @override
  List<SpeechEngine> get engines => _engines;

  @override
  SpeechEngine? get engine => _choice?.engine;

  @override
  bool get readsWithRussianVoice => _choice?.russianVoice ?? false;

  /// Looks through the engines now and whenever the app comes back from the
  /// background; call once after the first frame.
  Future<void> init() {
    if (!_watching) {
      WidgetsBinding.instance.addObserver(this);
      _watching = true;
    }

    return rescan();
  }

  @override
  Future<void> configure({String? engine, bool russianVoiceFallback = false}) {
    if (engine == _preferred && russianVoiceFallback == _russianVoiceFallback) {
      return Future.value();
    }
    _preferred = engine;
    _russianVoiceFallback = russianVoiceFallback;

    return _serial(_choose);
  }

  @override
  Future<void> rescan() => _serial(_scan);

  @override
  Future<void> speak(String latin, {double rate = 0.5, String? voiceName}) =>
      _serial(() => _speak(latin, rate, voiceName));

  @override
  Future<void> stop() => _guard(_platform.stop);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_background.contains(state)) {
      _inBackground = true;
    } else if (state == AppLifecycleState.resumed && _inBackground) {
      _inBackground = false;
      unawaited(rescan());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    if (_watching) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _serial(Future<void> Function() action) {
    final next = _after(_queue, action);
    _queue = next;

    return next;
  }

  Future<void> _after(
    Future<void> previous,
    Future<void> Function() action,
  ) async {
    await previous;
    await _guard(action);
  }

  /// Runs [action]; an engine error is logged and leaves no voice.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      debugPrint('Speech engine failed: $error');
      _choice = null;
      _notify();
    }
  }

  /// Asks every engine what it speaks, then picks one.
  Future<void> _scan() async {
    final first = await _platform.defaultEngine();
    final names = await _platform.engines();
    _labels = await _platform.engineLabels();
    _bound ??= first;
    final ordered = [?first, ...names.where((name) => name != first)];
    final found = {
      for (final name in _probeOrder(ordered)) name: await _probe(name),
    };
    _engines = [for (final name in ordered) ?found[name]];
    await _choose();
  }

  /// [names] with the engine in use first: starting an engine is slow.
  List<String> _probeOrder(List<String> names) => [
    ...names.where((name) => name == _bound),
    ...names.where((name) => name != _bound),
  ];

  /// What engine [name] speaks; a broken engine speaks nothing.
  Future<SpeechEngine> _probe(String name) async {
    try {
      await _bind(name);

      return SpeechEngine(
        name,
        displayName: _labels[name],
        serbianLanguage: await _firstAvailable(_serbianLanguages),
        voices: [
          for (final voice in await _platform.voices())
            if (voice.isSerbian) voice,
        ],
        russianLanguage: await _firstAvailable(_russianLanguages),
      );
    } on Object catch (error) {
      debugPrint('Speech engine $name failed: $error');

      return SpeechEngine(name, displayName: _labels[name]);
    }
  }

  Future<String?> _firstAvailable(List<String> languages) async {
    for (final language in languages) {
      if (await _platform.isLanguageAvailable(language)) return language;
    }

    return null;
  }

  Future<void> _bind(String name) async {
    if (_bound == name) return;
    _bound = null;
    await _platform.useEngine(name);
    _bound = name;
  }

  Future<void> _choose() async {
    final choice = SpeechChoice.pick(
      _engines,
      preferred: _preferred,
      russianVoiceFallback: _russianVoiceFallback,
    );
    if (choice != null) await _bind(choice.engine.name);
    _choice = choice;
    _notify();
  }

  Future<void> _speak(String latin, double rate, String? voiceName) async {
    final choice = _choice;
    if (choice == null) return;
    await _platform.stop();
    await _platform.setRate(rate);
    // Serbian engines read Cyrillic most reliably, a Russian voice only it.
    final cyrillic = Transliterator.toCyrillic(latin);
    if (choice.russianVoice) {
      await _platform.setLanguage(choice.engine.russianLanguage ?? 'ru');
      await _platform.speak(RussianVoiceText.fromCyrillic(cyrillic));
    } else {
      await _useSerbianVoice(choice.engine, voiceName);
      await _platform.speak(cyrillic);
    }
  }

  /// The voice chosen in the settings, else the engine's Serbian default,
  /// else its first Serbian voice.
  Future<void> _useSerbianVoice(SpeechEngine engine, String? voiceName) async {
    final chosen = engine.voices
        .where((voice) => voice.name == voiceName)
        .firstOrNull;
    final language = engine.serbianLanguage;
    if (chosen == null && language != null) {
      await _platform.setLanguage(language);
    } else {
      await _platform.setVoice(chosen ?? engine.voices.first);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
