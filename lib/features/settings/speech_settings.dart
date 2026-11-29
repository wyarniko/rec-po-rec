import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/speech_cache_tile.dart';
import 'package:rec_po_rec/features/settings/speech_engine_tile.dart';

/// «Озвучка»: the speech engine, the voice, the rate, speaking a word as
/// soon as it is shown, a check and the synthesized speech kept on the
/// device. Without a Serbian voice in any engine the section explains how
/// to install one and offers a Russian voice.
class SpeechSettings extends StatelessWidget {
  const new({super.key});

  /// How to get a Serbian voice; the app looks again when it comes back.
  static const installHint =
      'Ни в одном движке синтеза речи нет сербского голоса. Чтобы установить '
      'его в Google: Настройки Android → Язык и ввод → Синтез речи → Google '
      '→ Установить голосовые данные → сербский. Подойдёт и любой другой '
      'движок с сербским голосом, например RHVoice. Голос найдётся, когда вы '
      'вернётесь в приложение.';

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final settings = AppStoreScope.of(context).settings;
    final serbian = speech.isAvailable && !speech.readsWithRussianVoice;

    return SettingsSection(
      title: 'Озвучка',
      children: [
        if (speech.engines.isNotEmpty)
          SpeechEngineTile(speech: speech, selected: settings.speechEngine),
        if (serbian)
          _VoiceTile(voices: speech.voices, voiceName: settings.voiceName)
        else ...[
          const _InstallHint(),
          _RussianVoiceSwitch(
            value: settings.russianVoiceFallback,
            found: speech.isAvailable,
          ),
        ],
        _RateTile(rate: settings.speechRate),
        _AutoSpeakSwitch(value: settings.autoSpeak),
        _CheckTile(speech: speech, settings: settings),
        SpeechCacheTile(speech: speech),
      ],
    );
  }
}

/// The system voice or one of the Serbian voices of the engine in use.
class _VoiceTile extends StatelessWidget {
  const new({required this.voices, required this.voiceName});

  final List<SpeechVoice> voices;

  final String? voiceName;

  @override
  Widget build(BuildContext context) {
    // A voice of another engine is not used: the engine's default speaks.
    final known = voices.any((voice) => voice.name == voiceName);

    return ChoiceSettingTile<String?>(
      title: 'Голос',
      value: known ? voiceName : null,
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

/// Where to get a Serbian voice.
class _InstallHint extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const ListTile(
      title: Text('Сербского голоса нет'),
      subtitle: Text(SpeechSettings.installHint),
    );
  }
}

/// «Читать русским голосом»: Serbian text spelled for a Russian voice.
class _RussianVoiceSwitch extends StatelessWidget {
  const new({required this.value, required this.found});

  final bool value;

  /// A Russian voice was found.
  final bool found;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Читать русским голосом (приблизительно)'),
      subtitle: Text(
        value && !found
            ? 'Русского голоса тоже нет'
            : 'Буквы ј, љ, њ, ћ, ђ, џ читаются как й, ль, нь, ч, дж',
      ),
      value: value,
      onChanged: (on) => changeSettings(
        context,
        (old) => old.copyWith(russianVoiceFallback: on),
      ),
    );
  }
}

class _RateTile extends StatelessWidget {
  const new({required this.rate});

  final double rate;

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<double>(
      title: 'Скорость',
      value: rate,
      options: SettingOptions.speechRate,
      onChanged: (value) =>
          changeSettings(context, (old) => old.copyWith(speechRate: value)),
    );
  }
}

/// «Озвучивать сразу»: a word is spoken as soon as its card is shown.
class _AutoSpeakSwitch extends StatelessWidget {
  const new({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Озвучивать сразу'),
      subtitle: const Text('Слово звучит, как только карточка показана'),
      value: value,
      onChanged: (auto) =>
          changeSettings(context, (old) => old.copyWith(autoSpeak: auto)),
    );
  }
}

/// «Проверить озвучку»: speaks a phrase the way words are spoken. While
/// its sound is being prepared a spinner shows, and a tap cancels it.
class _CheckTile extends StatelessWidget {
  const new({required this.speech, required this.settings});

  static const _phrase = 'Dobar dan';

  final SpeechService speech;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SpeechStatus>(
      valueListenable: speech.status,
      builder: (context, status, _) => _preparing(status)
          ? ListTile(
              minTileHeight: 64,
              title: const Text('Проверить озвучку'),
              subtitle: const Text(SpeakButton.preparingLabel),
              trailing: const _Spinner(),
              onTap: _cancel,
            )
          : ListTile(
              minTileHeight: 64,
              enabled: speech.isAvailable,
              title: const Text('Проверить озвучку'),
              subtitle: const Text('Прозвучит «$_phrase»'),
              trailing: const Icon(Icons.volume_up_outlined),
              onTap: _check,
            ),
    );
  }

  bool _preparing(SpeechStatus status) => status.preparing == _phrase;

  void _check() => unawaited(
    speech.speak(
      _phrase,
      rate: settings.speechRate,
      voiceName: settings.voiceName,
    ),
  );

  void _cancel() => unawaited(speech.stop());
}

/// A spinner the size of an icon.
class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 24,
      child: Padding(
        padding: EdgeInsets.all(3),
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    );
  }
}
