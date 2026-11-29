import 'package:rec_po_rec/app/speech_service.dart';

const googleName = 'com.google.android.tts';
const rhVoiceName = 'com.github.olga_yakovleva.rhvoice.android';

const serbianVoice = SpeechVoice(name: 'sr-test-voice', locale: 'sr-RS');

const googleSerbian = SpeechEngine(
  googleName,
  serbianLanguage: 'sr-RS',
  voices: [serbianVoice],
  russianLanguage: 'ru-RU',
);
const googleRussian = SpeechEngine(googleName, russianLanguage: 'ru-RU');
const rhVoiceSerbian = SpeechEngine(rhVoiceName, serbianLanguage: 'sr-RS');

/// Speech with the given engines, the [engine] in use speaking, that
/// remembers what it was asked to say.
class FakeSpeech extends SilentSpeechService {
  new({
    this.engines = const [],
    this.engine,
    this.readsWithRussianVoice = false,
  });

  @override
  final List<SpeechEngine> engines;

  @override
  final SpeechEngine? engine;

  @override
  final bool readsWithRussianVoice;

  final spoken = <String>[];

  @override
  bool get isAvailable => engine != null;

  @override
  List<SpeechVoice> get voices =>
      readsWithRussianVoice ? const [] : engine?.voices ?? const [];

  @override
  Future<void> speak(String latin, {double rate = 0.5, String? voiceName}) {
    spoken.add(latin);

    return Future.value();
  }
}
