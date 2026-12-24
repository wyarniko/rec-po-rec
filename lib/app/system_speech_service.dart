import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/flutter_tts_platform.dart';
import 'package:rec_po_rec/app/ready_speech.dart';
import 'package:rec_po_rec/app/russian_voice_text.dart';
import 'package:rec_po_rec/app/speech_cache.dart';
import 'package:rec_po_rec/app/speech_choice.dart';
import 'package:rec_po_rec/app/speech_platform.dart';
import 'package:rec_po_rec/app/speech_queue.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/speech_utterance.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Speech through the text-to-speech engines installed on the device.
///
/// Every engine is asked for a Serbian voice, the default engine first; the
/// one chosen in the settings speaks if it has one, otherwise the first that
/// has. Without a Serbian voice anywhere a Russian voice can read instead
/// ([configure]). The engines are looked through again when the app comes
/// back from the background, since a voice may have been installed
/// meanwhile. Engine errors are logged and leave [isAvailable] `false`.
///
/// An engine may take seconds, going to the network: a text is synthesized
/// into a file once ([SpeechCache]) and later plays from it without the
/// engine. An engine that writes no file, fails, or takes longer than
/// [synthesisLimit] speaks the text by itself, as without the cache; one
/// that wrote no file or ran out of time speaks by itself until the engines
/// are looked through again.
///
/// A word with ready speech ([ReadySpeech]) plays its recording, with or
/// without an engine; the engine speaks the rest. Each request to speak
/// gets a number: a sound
/// ready only after a later request or [stop] is not played, but stays in
/// the cache.
class SystemSpeechService extends ChangeNotifier
    with WidgetsBindingObserver
    implements SpeechService {
  new({
    SpeechPlatform? platform,
    SpeechCache? cache,
    ReadySpeech? readySpeech,
    this.synthesisLimit = const Duration(seconds: 20),
  }) : _platform = platform ?? FlutterTtsPlatform(),
       _cache = cache ?? SpeechCache(),
       _ready = readySpeech;

  static const _serbianLanguages = ['sr-RS', 'sr-Latn-RS', 'sr-Cyrl-RS', 'sr'];

  static const _russianLanguages = ['ru-RU', 'ru'];

  static const Set<AppLifecycleState> _background = {
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  };

  /// A file not written in this time is given up: the engine speaks the
  /// text by itself.
  final Duration synthesisLimit;

  final SpeechPlatform _platform;

  final SpeechCache _cache;

  /// Recordings that come with the app; `null` — none.
  final ReadySpeech? _ready;

  /// Engine calls run one after another: a scan switches engines, and an
  /// engine writes one file at a time.
  final _queue = SpeechQueue();

  final _status = ValueNotifier<SpeechStatus>(SpeechStatus.idle);

  /// Engines that wrote no file or ran out of time.
  final _speakingItself = <String>{};

  var _engines = const <SpeechEngine>[];
  SpeechChoice? _choice;

  /// The engine [_platform] speaks with now, `null` when unknown.
  String? _bound;

  /// Names of the engines as Android shows them, by package.
  var _labels = const <String, String>{};

  String? _preferred;
  var _russianVoiceFallback = false;

  /// Number of the latest request to speak; [stop] moves it on too.
  var _request = 0;

  /// Moves on with [stop]: preparation asked for before does not start.
  var _preparation = 0;

  /// The engine may be speaking by itself: stopping has to stop it.
  var _engineSpeaks = false;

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

  @override
  ValueListenable<SpeechStatus> get status => _status;

  /// Reads the ready speech and looks through the engines now and whenever
  /// the app comes back from the background; call once after the first
  /// frame.
  Future<void> init() {
    if (!_watching) {
      WidgetsBinding.instance.addObserver(this);
      _watching = true;
    }
    unawaited(_ready?.load());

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
  Future<void> openSystemSettings() => _quietly(_platform.openSettings);

  @override
  Future<void> speak(
    String latin, {
    double rate = 0.5,
    String? voiceName,
  }) async {
    final number = ++_request;
    if (await _playReady(latin, number)) return;
    final utterance = _utterance(latin, rate, voiceName);
    if (utterance == null) return;
    final request = (number: number, latin: latin, utterance: utterance);
    final file = await _held(() => _soundOf(request));
    if (!_isCurrent(request)) return;
    await (file == null ? _engineSpeak(request) : _play(request, file));
  }

  @override
  Future<void> prepare(
    String latin, {
    double rate = 0.5,
    String? voiceName,
  }) async {
    final batch = _preparation;
    final utterance = _utterance(latin, rate, voiceName);
    // Copies a recording out of the app, so that it plays at once.
    if (await _ready?.find(latin) != null) return;
    if (utterance == null || _speakingItself.contains(utterance.engine)) return;
    await _queue.runLater(
      () => batch == _preparation && !_disposed
          ? _synthesize(utterance)
          : Future<File?>.value(),
    );
  }

  @override
  Future<void> stop() async {
    final number = ++_request;
    _preparation += 1;
    await _silence();
    _show(SpeechStatus.idle, number);
  }

  @override
  Future<SpeechCacheUsage> cacheUsage() async {
    try {
      return await _cache.usage();
    } on Object catch (error) {
      debugPrint('Speech cache is not readable: $error');

      return SpeechCacheUsage.empty;
    }
  }

  @override
  Future<void> clearCache() => _quietly(_cache.clear);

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
    _status.dispose();
    super.dispose();
  }

  Future<void> _serial(Future<void> Function() action) =>
      _queue.run(() => _guard(action));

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
    _speakingItself.clear();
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

  /// What the engine in use is asked to say for [latin]; `null` without a
  /// voice. Serbian engines read Cyrillic most reliably, a Russian voice
  /// only it.
  SpeechUtterance? _utterance(String latin, double rate, String? voiceName) {
    final choice = _choice;
    if (choice == null) return null;
    final engine = choice.engine;
    final cyrillic = Transliterator.toCyrillic(latin);
    if (choice.russianVoice) {
      return SpeechUtterance(
        engine: engine.name,
        text: RussianVoiceText.fromCyrillic(cyrillic),
        rate: rate,
        language: engine.russianLanguage ?? 'ru',
        russianVoice: true,
      );
    }
    final voice = _serbianVoice(engine, voiceName);

    return SpeechUtterance(
      engine: engine.name,
      text: cyrillic,
      rate: rate,
      voice: voice,
      language: voice == null ? engine.serbianLanguage : null,
    );
  }

  /// The sound of [request]: kept in the cache, or synthesized now while
  /// [status] says it is being prepared; `null` when the engine is to speak
  /// by itself.
  Future<File?> _soundOf(_Request request) async {
    await _silence();
    final utterance = request.utterance;
    final kept = await _find(utterance);
    if (kept != null || _speakingItself.contains(utterance.engine)) {
      return kept;
    }
    _show(SpeechStatus(preparing: request.latin), request.number);

    return await _queue.run(
      () =>
          _isCurrent(request) ? _synthesize(utterance) : Future<File?>.value(),
    );
  }

  /// Writes the sound of [utterance] to the cache unless it is there
  /// already; `null` when the engine wrote none.
  Future<File?> _synthesize(SpeechUtterance utterance) async {
    final kept = await _find(utterance);
    if (kept != null || utterance.engine != _bound) return kept;

    return await _store(utterance);
  }

  /// Has the engine write the sound of [utterance] to the cache; an engine
  /// that wrote no speech or ran out of time speaks by itself from now on.
  Future<File?> _store(SpeechUtterance utterance) async {
    try {
      await _use(utterance);
      final file = await _cache.store(
        utterance,
        (path) => _write(utterance, path),
      );
      if (file == null) _speakingItself.add(utterance.engine);

      return file;
    } on TimeoutException {
      _speakingItself.add(utterance.engine);
      // Frees the engine, which writes one file at a time.
      await _quietly(_platform.stop);
    } on Object catch (error) {
      debugPrint('Speech synthesis failed: $error');
    }

    return null;
  }

  Future<void> _write(SpeechUtterance utterance, String path) =>
      _platform.synthesizeToFile(utterance.text, path).timeout(synthesisLimit);

  /// Plays [file] for [request]; a file that does not play is deleted and
  /// the engine speaks instead.
  Future<void> _play(_Request request, File file) async {
    _show(SpeechStatus(sounding: request.latin), request.number);
    try {
      await _cache.touch(file);
      await _platform.playFile(file.path);
    } on Object catch (error) {
      debugPrint('Speech file did not play: $error');
      await _quietly(() => _cache.remove(file));
      await _engineSpeak(request);
    }
    _show(SpeechStatus.idle, request.number);
  }

  /// Plays the ready speech of [latin] for request [number]; `false` when
  /// there is none or it does not play, and the engine is to speak.
  Future<bool> _playReady(String latin, int number) async {
    final file = await _ready?.find(latin);
    if (file == null) return false;
    await _silence();
    if (!_isLatest(number)) return true;
    _show(SpeechStatus(sounding: latin), number);
    try {
      await _platform.playFile(file.path);
    } on Object catch (error) {
      debugPrint('Ready speech did not play: $error');
      _ready?.reject(latin);

      return false;
    } finally {
      _show(SpeechStatus.idle, number);
    }

    return true;
  }

  /// The engine speaks [request] by itself, without a file.
  Future<void> _engineSpeak(_Request request) => _serial(() async {
    if (!_isCurrent(request)) return;
    _show(SpeechStatus.idle, request.number);
    await _use(request.utterance);
    _engineSpeaks = true;
    await _platform.speak(request.utterance.text);
  });

  Future<void> _use(SpeechUtterance utterance) async {
    await _platform.setRate(utterance.rate);
    final voice = utterance.voice;
    final language = utterance.language;
    if (voice != null) {
      await _platform.setVoice(voice);
    } else if (language != null) {
      await _platform.setLanguage(language);
    }
  }

  /// Cuts short what sounds: a file at once, the engine's own speech once
  /// the engine is free, since it may be writing a file meanwhile.
  Future<void> _silence() async {
    if (_engineSpeaks) {
      _engineSpeaks = false;
      unawaited(_queue.run(() => _quietly(_platform.stop)));
    }
    await _quietly(_platform.stopFile);
  }

  Future<File?> _find(SpeechUtterance utterance) async {
    try {
      return await _cache.find(utterance);
    } on Object catch (error) {
      debugPrint('Speech cache is not readable: $error');

      return null;
    }
  }

  /// Runs [action] with preparation held back, so that a request to speak
  /// goes before preparation asked for at the same time.
  Future<T> _held<T>(Future<T> Function() action) async {
    _queue.hold();
    try {
      return await action();
    } finally {
      _queue.release();
    }
  }

  bool _isCurrent(_Request request) => _isLatest(request.number);

  bool _isLatest(int number) => number == _request && !_disposed;

  /// Shows [next] unless a later request or [stop] came after [number].
  void _show(SpeechStatus next, int number) {
    if (number == _request && !_disposed) _status.value = next;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  /// The voice chosen in the settings, else none when the engine has a
  /// Serbian default, else its first Serbian voice.
  static SpeechVoice? _serbianVoice(SpeechEngine engine, String? voiceName) {
    final chosen = engine.voices
        .where((voice) => voice.name == voiceName)
        .firstOrNull;
    if (chosen != null || engine.serbianLanguage != null) return chosen;

    return engine.voices.firstOrNull;
  }

  /// Runs [action]; an error is logged and changes nothing.
  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      debugPrint('Speech: $error');
    }
  }
}

/// A request to speak: its number, the text as asked and what the engine is
/// asked to say.
typedef _Request = ({int number, String latin, SpeechUtterance utterance});
