import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

/// Speech with the voice and rate from the settings.
extension SettingsSpeech on SpeechService {
  /// Speaks [latin] Serbian text as [settings] say.
  Future<void> say(String latin, AppSettings settings) =>
      speak(latin, rate: settings.speechRate, voiceName: settings.voiceName);
}
