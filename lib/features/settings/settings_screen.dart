import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/settings/about_settings.dart';
import 'package:rec_po_rec/features/settings/card_settings.dart';
import 'package:rec_po_rec/features/settings/data_settings.dart';
import 'package:rec_po_rec/features/settings/gesture_settings.dart';
import 'package:rec_po_rec/features/settings/learning_settings.dart';
import 'package:rec_po_rec/features/settings/speech_settings.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Настройки» tab: a list of sections. Every change is saved at once.
class SettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ScreenTitle('Настройки'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            children: const [
              CardSettings(),
              LearningSettings(),
              SpeechSettings(),
              GestureSettings(),
              DataSettings(),
              AboutSettings(),
            ],
          ),
        ),
      ],
    );
  }
}
