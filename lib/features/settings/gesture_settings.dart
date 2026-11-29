import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Жесты»: which side means «знаю».
class GestureSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final inverted = AppStoreScope.of(context).settings.invertSwipes;

    return SettingsSection(
      title: 'Жесты',
      children: [
        SwitchListTile(
          title: const Text('Инвертировать свайпы'),
          subtitle: Text(
            inverted ? 'Сейчас: влево — «не знаю»' : 'Сейчас: влево — «знаю»',
          ),
          value: inverted,
          onChanged: (invert) => changeSettings(
            context,
            (old) => old.copyWith(invertSwipes: invert),
          ),
        ),
      ],
    );
  }
}
