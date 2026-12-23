import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/settings/about_settings.dart';
import 'package:rec_po_rec/features/settings/card_settings.dart';
import 'package:rec_po_rec/features/settings/data_settings.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/settings/main_settings.dart';
import 'package:rec_po_rec/features/settings/session_settings.dart';
import 'package:rec_po_rec/features/settings/setting_row.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/speech_settings.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Настройки» tab: the settings people change, then pages with the
/// rest — «Занятие», «Карточка», «Голос», «Данные» — and the help. Every
/// change is saved at once.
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
            children: const [MainSettings(), _Pages(), _Help()],
          ),
        ),
      ],
    );
  }
}

/// The second level.
class _Pages extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final serbian = speech.isAvailable && !speech.readsWithRussianVoice;

    return SettingsSection(
      children: [
        const _PageRow(title: 'Занятие', body: SessionSettings()),
        const _PageRow(title: 'Карточка', body: CardSettings()),
        _PageRow(
          title: 'Голос',
          value: serbian ? null : 'Сербского нет',
          body: const SpeechSettings(),
        ),
        const _PageRow(title: 'Данные', body: DataSettings()),
      ],
    );
  }
}

class _Help extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      children: [
        SettingRow(
          title: 'Как это работает',
          onTap: () => unawaited(openHowItWorks(context)),
        ),
        SettingRow(
          title: 'Как читать',
          onTap: () => unawaited(openHowToRead(context)),
        ),
        const _PageRow(title: 'О приложении', body: AboutSettings()),
      ],
    );
  }
}

/// A row that opens a [SettingsPage] of the same name.
class _PageRow extends StatelessWidget {
  const new({required this.title, required this.body, this.value});

  final String title;

  final Widget body;

  /// What the person should know before opening the page.
  final String? value;

  @override
  Widget build(BuildContext context) {
    return SettingRow(
      title: title,
      value: value,
      onTap: () =>
          unawaited(openSettingsPage(context, title: title, body: body)),
    );
  }
}
