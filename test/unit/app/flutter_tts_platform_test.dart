import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/flutter_tts_platform.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

import 'fake_speech_platform.dart';

const _channel = MethodChannel('flutter_tts');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late Map<String, Object?> answers;

  setUp(() {
    calls = [];
    answers = {};
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);

      return answers[call.method];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  });

  test('lists the engines by package', () async {
    answers['getEngines'] = [google, 7, rhVoice];
    answers['getDefaultEngine'] = google;

    expect(await FlutterTtsPlatform().engines(), [google, rhVoice]);
    expect(await FlutterTtsPlatform().defaultEngine(), google);
  });

  test('unexpected answers mean nothing is there', () async {
    answers['getDefaultEngine'] = 1;
    answers['isLanguageAvailable'] = 1;
    final platform = FlutterTtsPlatform();

    expect(await platform.engines(), isEmpty);
    expect(await platform.defaultEngine(), isNull);
    expect(await platform.voices(), isEmpty);
    expect(await platform.isLanguageAvailable('sr-RS'), isFalse);
  });

  test('asks for a language', () async {
    answers['isLanguageAvailable'] = true;

    expect(await FlutterTtsPlatform().isLanguageAvailable('sr-RS'), isTrue);
    expect(calls.single.arguments, 'sr-RS');
  });

  test('gives only installed offline voices', () async {
    answers['getVoices'] = [
      {'name': 'sr-test-voice', 'locale': 'sr-RS', 'features': ''},
      {'name': 'sr-plain-voice', 'locale': 'sr-RS'},
      {
        'name': 'sr-missing-voice',
        'locale': 'sr-RS',
        'features': 'networkTimeoutMs\tnotInstalled',
      },
      {'name': 'sr-network-voice', 'locale': 'sr-RS', 'network_required': '1'},
      'not a voice',
    ];

    final voices = await FlutterTtsPlatform().voices();

    expect(
      [for (final voice in voices) voice.name],
      ['sr-test-voice', 'sr-plain-voice'],
    );
    expect(voices.first.locale, 'sr-RS');
  });

  test('passes engine, voice, rate and text to the plugin', () async {
    final platform = FlutterTtsPlatform();

    await platform.useEngine(rhVoice);
    await platform.setVoice(serbianVoice);
    await platform.setLanguage('ru-RU');
    await platform.setRate(0.65);
    await platform.speak('вода');
    await platform.stop();

    expect(
      [for (final call in calls) call.method],
      [
        'setEngine',
        'setVoice',
        'setLanguage',
        'setSpeechRate',
        'speak',
        'stop',
      ],
    );
    expect(calls.first.arguments, rhVoice);
    expect(calls[1].arguments, {'name': 'sr-test-voice', 'locale': 'sr-RS'});
    expect(calls[3].arguments, 0.65);
  });

  test('a Serbian voice is told by its language', () {
    for (final locale in ['sr-RS', 'sr-Latn-RS', 'sr_RS', 'SR', 'srp']) {
      expect(
        SpeechVoice(name: 'test', locale: locale).isSerbian,
        isTrue,
        reason: locale,
      );
    }
    for (final locale in ['ru-RU', 'hr-HR', 'srn', '']) {
      expect(
        SpeechVoice(name: 'test', locale: locale).isSerbian,
        isFalse,
        reason: locale,
      );
    }
  });
}
