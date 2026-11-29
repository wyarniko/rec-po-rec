import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/speech_utterance.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

const _voice = SpeechVoice(name: 'sr-test-voice', locale: 'sr-RS');

const _base = SpeechUtterance(
  engine: 'com.google.android.tts',
  text: 'вода',
  rate: 0.5,
  language: 'sr-RS',
);

void main() {
  test('the key is 16 hex digits and the same for the same sound', () {
    expect(_base.key, matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(
      const SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'вода',
        rate: 0.5,
        language: 'sr-RS',
      ).key,
      _base.key,
    );
  });

  test('the key changes with anything that changes the sound', () {
    const others = [
      SpeechUtterance(
        engine: 'com.kursx.tts',
        text: 'вода',
        rate: 0.5,
        language: 'sr-RS',
      ),
      SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'рука',
        rate: 0.5,
        language: 'sr-RS',
      ),
      SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'вода',
        rate: 0.65,
        language: 'sr-RS',
      ),
      SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'вода',
        rate: 0.5,
        voice: _voice,
      ),
      SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'вода',
        rate: 0.5,
        language: 'sr-Latn-RS',
      ),
      SpeechUtterance(
        engine: 'com.google.android.tts',
        text: 'вода',
        rate: 0.5,
        language: 'sr-RS',
        russianVoice: true,
      ),
    ];

    final keys = {_base.key, for (final other in others) other.key};

    expect(keys, hasLength(others.length + 1));
  });
}
