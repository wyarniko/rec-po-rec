import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';

/// «Справка»: «Как это работает», «Как читать», the sources of the
/// dictionary and the version.
class HelpSettingsScreen extends StatelessWidget {
  const new({super.key});

  /// Version from `pubspec.yaml`, as the build embedded it.
  static String get version {
    const name = appBuildName;
    if (name == null) return 'неизвестна';
    const number = appBuildNumber;

    return number == null ? name : '$name ($number)';
  }

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Справка',
      children: [
        const SettingsSection(
          children: [
            _LinkTile(
              title: 'Как это работает',
              subtitle: 'Путь слова, жесты и кнопки, цель дня и серия',
              open: openHowItWorks,
            ),
            _LinkTile(
              title: 'Как читать',
              subtitle: 'Буквы и звуки',
              open: openHowToRead,
            ),
          ],
        ),
        SettingsSection(
          title: 'О приложении',
          children: [
            const _LinkTile(
              title: 'Источники',
              subtitle: 'Откуда словарь, лицензии',
              open: openSources,
            ),
            ListTile(title: const Text('Версия'), subtitle: Text(version)),
          ],
        ),
      ],
    );
  }
}

/// A line that opens another screen.
class _LinkTile extends StatelessWidget {
  const new({required this.title, required this.subtitle, required this.open});

  final String title;

  final String subtitle;

  final Future<void> Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 64,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(open(context)),
    );
  }
}
