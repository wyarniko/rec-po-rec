import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';

/// «О приложении»: the sources of the dictionary, «Как читать» and the
/// version.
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
      title: 'О приложении',
      children: [
        ListTile(
          title: const Text('Источники'),
          subtitle: const Text('Откуда словарь, лицензии'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(openSources(context)),
        ),
        ListTile(
          title: const Text('Как читать'),
          subtitle: const Text('Буквы и звуки'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(openHowToRead(context)),
        ),
        ListTile(title: const Text('Версия'), subtitle: Text(version)),
      ],
    );
  }
}
