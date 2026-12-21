import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/inline_choice.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/speech_engine_tile.dart';
import 'package:rec_po_rec/features/settings/speech_status_panel.dart';

/// «Озвучка»: which voice reads, how fast and when, and the engine and
/// voice for those who need another one. Without a Serbian voice in any
/// engine it explains how to install one and offers a Russian voice.
class SpeechSettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final serbian = speech.isAvailable && !speech.readsWithRussianVoice;

    return SettingsPage(
      title: 'Озвучка',
      children: [
        const SpeechStatusPanel(),
        const SizedBox(height: 16),
        if (!serbian)
          SettingsSection(children: [_RussianVoice(found: speech.isAvailable)]),
        SettingsSection(
          title: 'Как звучит',
          children: [
            _Rate(enabled: speech.isAvailable),
            _AutoSpeak(enabled: speech.isAvailable),
          ],
        ),
        _Advanced(speech: speech, serbian: serbian),
      ],
    );
  }
}

/// «Дополнительно»: the engine and, with a Serbian one, the voice.
class _Advanced extends StatelessWidget {
  const new({required this.speech, required this.serbian});

  final SpeechService speech;

  final bool serbian;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;
    final hasEngines = speech.engines.isNotEmpty;
    if (!hasEngines && !serbian) return const SizedBox.shrink();

    return SettingsSection(
      title: 'Дополнительно',
      children: [
        if (hasEngines)
          SpeechEngineTile(speech: speech, selected: settings.speechEngine),
        if (serbian)
          _VoiceTile(voices: speech.voices, voiceName: settings.voiceName),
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

/// «Читать русским голосом»: Serbian text spelled for a Russian voice.
class _RussianVoice extends StatelessWidget {
  const new({required this.found});

  /// A Russian voice was found.
  final bool found;

  @override
  Widget build(BuildContext context) {
    final value = AppStoreScope.of(context).settings.russianVoiceFallback;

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

class _Rate extends StatelessWidget {
  const new({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InlineChoice<double>(
      title: 'Скорость',
      value: AppStoreScope.of(context).settings.speechRate,
      options: SettingOptions.speechRate,
      onChanged: enabled
          ? (rate) =>
                changeSettings(context, (old) => old.copyWith(speechRate: rate))
          : null,
    );
  }
}

/// «Озвучивать сразу»: a word is spoken as soon as its card is shown.
class _AutoSpeak extends StatelessWidget {
  const new({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Озвучивать сразу'),
      subtitle: const Text('Слово звучит, как только карточка показана'),
      value: AppStoreScope.of(context).settings.autoSpeak,
      onChanged: enabled
          ? (auto) =>
                changeSettings(context, (old) => old.copyWith(autoSpeak: auto))
          : null,
    );
  }
}
