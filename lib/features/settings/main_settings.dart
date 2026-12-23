import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// The settings people change, first on the tab: the daily goal, the
/// script, speaking a word as soon as it is shown and the form drills.
class MainSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSection(
      children: [
        _DailyGoalTile(),
        _ScriptTile(),
        _AutoSpeakTile(),
        _FormDrillsTile(),
      ],
    );
  }
}

class _DailyGoalTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<int>(
      title: 'Цель дня',
      value: AppStoreScope.of(context).settings.dailyGoal,
      options: SettingOptions.dailyGoal,
      describe: wordsText,
      inline: true,
      onChanged: (goal) =>
          changeSettings(context, (old) => old.copyWith(dailyGoal: goal)),
    );
  }
}

class _ScriptTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<ScriptMode>(
      title: 'Письмо',
      value: AppStoreScope.of(context).settings.script,
      options: SettingOptions.script,
      describe: SettingOptions.scriptText,
      inline: true,
      onChanged: (script) =>
          changeSettings(context, (old) => old.copyWith(script: script)),
    );
  }
}

/// «Озвучивать сразу»: a word is spoken as soon as its card is shown.
class _AutoSpeakTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Озвучивать сразу'),
      value: AppStoreScope.of(context).settings.autoSpeak,
      onChanged: (auto) =>
          changeSettings(context, (old) => old.copyWith(autoSpeak: auto)),
    );
  }
}

/// «Тренировка форм»: off by default; turning it off keeps the progress.
class _FormDrillsTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Тренировка форм'),
      value: AppStoreScope.of(context).settings.formDrills,
      onChanged: (on) =>
          changeSettings(context, (old) => old.copyWith(formDrills: on)),
    );
  }
}
