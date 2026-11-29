import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_dialog.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// «Движок синтеза речи»: the installed engines, each marked by whether it
/// has a Serbian voice. The subtitle names the engine that speaks.
class SpeechEngineTile extends StatelessWidget {
  const new({required this.speech, required this.selected, super.key});

  static const title = 'Движок синтеза речи';

  static const _automatic = 'Автоматически';

  final SpeechService speech;

  /// The engine chosen in the settings, `null` for automatic.
  final String? selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 64,
      title: const Text(title),
      subtitle: Text(_current),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(_choose(context)),
    );
  }

  /// The engine that speaks; while none does, the chosen one.
  String get _current {
    final speaking = speech.engine?.label;
    final chosen = selected;
    if (chosen == null) {
      return speaking == null ? _automatic : '$_automatic: $speaking';
    }

    return speaking ?? _labelOf(chosen);
  }

  List<SettingOption<String?>> get _options => [
    const SettingOption(
      null,
      _automatic,
      description: 'Первый движок с сербским голосом',
    ),
    for (final engine in speech.engines)
      SettingOption(engine.name, engine.label, description: _describe(engine)),
  ];

  String _labelOf(String name) =>
      speech.engines
          .where((engine) => engine.name == name)
          .firstOrNull
          ?.label ??
      name;

  Future<void> _choose(BuildContext context) async {
    final chosen = await ChoiceDialog.show<String?>(
      context,
      title: title,
      options: _options,
      selected: selected,
    );
    if (chosen == null || chosen.value == selected || !context.mounted) return;
    changeSettings(context, (old) => _withEngine(old, chosen.value));
  }

  /// Whether [engine] has a Serbian voice, and its package under a known
  /// name.
  static String _describe(SpeechEngine engine) {
    final voice = engine.hasSerbian
        ? 'Есть сербский голос'
        : 'Нет сербского голоса';

    return engine.label == engine.name ? voice : '$voice\n${engine.name}';
  }

  /// Voices belong to an engine, so a new engine starts with its default.
  static AppSettings _withEngine(AppSettings old, String? engine) =>
      engine == null
      ? old.copyWith(clearSpeechEngine: true, clearVoiceName: true)
      : old.copyWith(speechEngine: engine, clearVoiceName: true);
}
