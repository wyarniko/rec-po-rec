import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/settings/appearance_settings.dart';
import 'package:rec_po_rec/features/settings/card_settings.dart';
import 'package:rec_po_rec/features/settings/data_settings.dart';
import 'package:rec_po_rec/features/settings/gesture_settings.dart';
import 'package:rec_po_rec/features/settings/help_settings.dart';
import 'package:rec_po_rec/features/settings/learning_settings.dart';
import 'package:rec_po_rec/features/settings/speech_settings.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Настройки» tab: «Как учить», «Жесты», «Карточка», «Оформление»,
/// «Озвучка», «Данные» and «Справка». Every change is saved at once.
class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenTitle('Настройки'),
        Expanded(
          child: ListView(
            // Clear of the floating tab bar.
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              8 + MediaQuery.paddingOf(context).bottom,
            ),
            children: const [
              LearningSettings(),
              GestureSettings(),
              CardSettings(),
              AppearanceSettings(),
              SpeechSettings(),
              DataSettings(),
              HelpSettings(),
            ],
          ),
        ),
      ],
    );
  }
}
