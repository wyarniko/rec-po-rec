import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/speech_choice.dart';
import 'package:rec_po_rec/app/speech_engine.dart';

import 'fake_speech_platform.dart';

const _googleRussian = SpeechEngine(google, russianLanguage: 'ru-RU');
const _googleSerbian = SpeechEngine(google, serbianLanguage: 'sr-RS');
const _rhVoiceSerbian = SpeechEngine(rhVoice, serbianLanguage: 'sr-RS');
const _rhVoiceRussian = SpeechEngine(rhVoice, russianLanguage: 'ru-RU');
const _silent = SpeechEngine(other);

void main() {
  group('with a Serbian voice', () {
    test('takes the first engine that has one', () {
      final choice = SpeechChoice.pick(const [
        _googleRussian,
        _rhVoiceSerbian,
      ], russianVoiceFallback: true);

      expect(choice?.engine, _rhVoiceSerbian);
      expect(choice?.russianVoice, isFalse);
    });

    test('takes the preferred engine if it has one', () {
      final choice = SpeechChoice.pick(const [
        _googleSerbian,
        _rhVoiceSerbian,
      ], preferred: rhVoice);

      expect(choice?.engine, _rhVoiceSerbian);
    });

    test('ignores a preferred engine without one', () {
      final choice = SpeechChoice.pick(const [
        _silent,
        _googleSerbian,
      ], preferred: other);

      expect(choice?.engine, _googleSerbian);
    });

    test('counts an engine with Serbian voices only', () {
      const voices = SpeechEngine(other, voices: [serbianVoice]);

      expect(voices.hasSerbian, isTrue);
      expect(SpeechChoice.pick(const [_googleRussian, voices])?.engine, voices);
    });
  });

  group('without a Serbian voice', () {
    test('nothing speaks unless the Russian voice fallback is on', () {
      expect(SpeechChoice.pick(const [_googleRussian]), isNull);
    });

    test('a Russian voice reads, the preferred engine first', () {
      final first = SpeechChoice.pick(const [
        _googleRussian,
        _rhVoiceRussian,
      ], russianVoiceFallback: true);
      final preferred = SpeechChoice.pick(
        const [_googleRussian, _rhVoiceRussian],
        preferred: rhVoice,
        russianVoiceFallback: true,
      );

      expect(first?.engine, _googleRussian);
      expect(first?.russianVoice, isTrue);
      expect(preferred?.engine, _rhVoiceRussian);
    });

    test('nothing speaks without a Russian voice either', () {
      expect(
        SpeechChoice.pick(const [_silent], russianVoiceFallback: true),
        isNull,
      );
      expect(SpeechChoice.pick(const [], russianVoiceFallback: true), isNull);
    });
  });

  test('a known engine has a readable name, another its package', () {
    expect(_googleRussian.label, 'Google');
    expect(_rhVoiceSerbian.label, 'RHVoice');
    expect(_silent.label, other);
  });
}
