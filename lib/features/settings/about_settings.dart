import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';

/// «О приложении»: the sources of the dictionary and the version.
class AboutSettings extends StatelessWidget {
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
    return SettingsSection(
      children: [
        ListTile(
          minTileHeight: 64,
          title: const Text('Источники'),
          subtitle: const Text('Откуда словарь, лицензии'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(openSources(context)),
        ),
        ListTile(title: const Text('Версия'), subtitle: Text(version)),
      ],
    );
  }
}
