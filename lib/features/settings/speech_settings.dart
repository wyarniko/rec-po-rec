import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Озвучка»: the voice, the rate and speaking a word as soon as it is
/// shown. Without a Serbian voice the section explains how to install one.
class SpeechSettings extends StatelessWidget {
  const new({super.key});

  /// Where Android keeps the Serbian voice data.
  static const installHint =
      'Сербского голоса на устройстве нет. Настройки Android → Язык и ввод '
      '→ Синтез речи → Google → установить голосовые данные: сербский. '
      'Затем перезапустите приложение.';

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final settings = AppStoreScope.of(context).settings;

    return SettingsSection(
      title: 'Озвучка',
      children: [
        if (speech.isAvailable)
          _VoiceTile(voices: speech.voices, voiceName: settings.voiceName)
        else
          const ListTile(title: Text('Голос'), subtitle: Text(installHint)),
        ChoiceSettingTile<double>(
          title: 'Скорость',
          value: settings.speechRate,
          options: SettingOptions.speechRate,
          onChanged: (rate) =>
              changeSettings(context, (old) => old.copyWith(speechRate: rate)),
        ),
        SwitchListTile(
          title: const Text('Озвучивать сразу'),
          subtitle: const Text('Слово звучит, как только карточка показана'),
          value: settings.autoSpeak,
          onChanged: (auto) =>
              changeSettings(context, (old) => old.copyWith(autoSpeak: auto)),
        ),
      ],
    );
  }
}

/// The system voice or one of the Serbian voices of the device.
class _VoiceTile extends StatelessWidget {
  const new({required this.voices, required this.voiceName});

  final List<SpeechVoice> voices;

  final String? voiceName;

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<String?>(
      title: 'Голос',
      value: voiceName,
      options: [
        const SettingOption(null, 'Системный, сербский'),
        for (final voice in voices)
          SettingOption(voice.name, voice.name, description: voice.locale),
      ],
      onChanged: (name) => changeSettings(
        context,
        (old) => name == null
            ? old.copyWith(clearVoiceName: true)
            : old.copyWith(voiceName: name),
      ),
    );
  }
}
