import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// A text-to-speech voice of the device.
@immutable
class SpeechVoice {
  const new({required this.name, required this.locale});

  final String name;

  final String locale;
}

/// Speaks Serbian words and examples with the system speech engine.
///
/// If the device has no Serbian voice, [isAvailable] is `false` and the
/// speak buttons are hidden (`docs/product/dictionary.md`, "Озвучка").
abstract interface class SpeechService implements Listenable {
  /// A Serbian voice is installed.
  bool get isAvailable;

  /// Serbian voices of the device.
  List<SpeechVoice> get voices;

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
  Future<void> speak(String latin, {double rate = 0.5, String? voiceName}) =>
      Future.value();

  @override
  Future<void> stop() => Future.value();
}

/// Speech through the `flutter_tts` plugin and the Android TTS engine.
class SystemSpeechService extends ChangeNotifier implements SpeechService {
  new({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  static const _languages = ['sr-RS', 'sr-Latn-RS', 'sr'];

  final FlutterTts _tts;
  var _available = false;
  var _voices = const <SpeechVoice>[];

  @override
  bool get isAvailable => _available;

  @override
  List<SpeechVoice> get voices => _voices;

  /// Looks for a Serbian voice; call once after the first frame.
  Future<void> init() async {
    try {
      _available = await _selectLanguage();
      _voices = await _serbianVoices();
    } on Object catch (error) {
      debugPrint('Speech engine is not available: $error');
      _available = false;
    }
    notifyListeners();
  }

  @override
  Future<void> speak(
    String latin, {
    double rate = 0.5,
    String? voiceName,
  }) async {
    if (!_available) return;
    await _tts.stop();
    await _tts.setSpeechRate(rate);
    final voice = _voices.where((voice) => voice.name == voiceName).firstOrNull;
    if (voice != null) {
      await _tts.setVoice({'name': voice.name, 'locale': voice.locale});
    }
    // Serbian engines read Cyrillic most reliably.
    await _tts.speak(Transliterator.toCyrillic(latin));
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  Future<bool> _selectLanguage() async {
    for (final language in _languages) {
      final available = await _tts.isLanguageAvailable(language);
      if (available == true) {
        await _tts.setLanguage(language);

        return true;
      }
    }

    return false;
  }

  Future<List<SpeechVoice>> _serbianVoices() async {
    final raw = await _tts.getVoices;
    if (raw is! List) return const [];

    return [
      for (final item in raw)
        if (item is Map && '${item['locale']}'.toLowerCase().startsWith('sr'))
          SpeechVoice(name: '${item['name']}', locale: '${item['locale']}'),
    ];
  }
}
