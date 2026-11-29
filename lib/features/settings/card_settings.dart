import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Карточка»: script, stress and when the photo is shown.
class CardSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return SettingsSection(
      title: 'Карточка',
      children: [
        ChoiceSettingTile<ScriptMode>(
          title: 'Письмо',
          value: settings.script,
          options: SettingOptions.script,
          onChanged: (script) =>
              changeSettings(context, (old) => old.copyWith(script: script)),
        ),
        _StressTile(show: settings.showStress),
        ChoiceSettingTile<ImageTiming>(
          title: 'Когда показывать картинку',
          value: settings.imageTiming,
          options: SettingOptions.imageTiming,
          onChanged: (timing) => changeSettings(
            context,
            (old) => old.copyWith(imageTiming: timing),
          ),
        ),
      ],
    );
  }
}

class _StressTile extends StatelessWidget {
  const new({required this.show});

  final bool show;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Показывать ударение'),
      subtitle: const Text('Ударная гласная выделена цветом'),
      value: show,
      onChanged: (show) =>
          changeSettings(context, (old) => old.copyWith(showStress: show)),
    );
  }
}
