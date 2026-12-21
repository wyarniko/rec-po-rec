import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/card_preview.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/inline_choice.dart';
import 'package:rec_po_rec/features/settings/radio_rows.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/wallpaper_tile.dart';

/// «Оформление»: a sample card over what changes it — the script, the
/// stress and the picture — and «Цвета обоев».
class AppearanceSettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsPage(
      title: 'Оформление',
      children: [
        CardPreview(),
        SizedBox(height: 20),
        SettingsSection(title: 'Карточка', children: [_Script(), _Stress()]),
        SettingsSection(
          title: 'Когда показывать картинку',
          children: [_Picture()],
        ),
        SettingsSection(title: 'Приложение', children: [WallpaperTile()]),
      ],
    );
  }
}

class _Script extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return InlineChoice<ScriptMode>(
      title: 'Письмо',
      value: AppStoreScope.of(context).settings.script,
      options: SettingOptions.script,
      onChanged: (script) =>
          changeSettings(context, (old) => old.copyWith(script: script)),
    );
  }
}

class _Stress extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Показывать ударение'),
      subtitle: const Text('Ударная гласная подчёркнута'),
      value: AppStoreScope.of(context).settings.showStress,
      onChanged: (show) =>
          changeSettings(context, (old) => old.copyWith(showStress: show)),
    );
  }
}

class _Picture extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return RadioRows<ImageTiming>(
      options: SettingOptions.imageTiming,
      value: AppStoreScope.of(context).settings.imageTiming,
      onChanged: (timing) =>
          changeSettings(context, (old) => old.copyWith(imageTiming: timing)),
    );
  }
}
