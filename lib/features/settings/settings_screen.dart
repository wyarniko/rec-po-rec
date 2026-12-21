import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/appearance_settings_screen.dart';
import 'package:rec_po_rec/features/settings/data_settings_screen.dart';
import 'package:rec_po_rec/features/settings/goal_setting.dart';
import 'package:rec_po_rec/features/settings/help_settings_screen.dart';
import 'package:rec_po_rec/features/settings/lesson_settings_screen.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_link_tile.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/speech_settings_screen.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Настройки» tab: the daily goal in place, and the other settings
/// behind rows by what they are about. Every change is saved at once.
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
              Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: CaptionText('Цель дня'),
              ),
              GoalSetting(),
              SizedBox(height: 16),
              _Sections(),
              _Help(),
              _Version(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Sections extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);

    return SettingsSection(
      children: [
        SettingsLinkTile(
          icon: Icons.school_outlined,
          title: 'Занятие',
          subtitle: 'Что вспоминать, проверка, жесты',
          page: (_) => const LessonSettingsScreen(),
        ),
        SettingsLinkTile(
          icon: Icons.palette_outlined,
          title: 'Оформление',
          subtitle: 'Карточка, письмо, цвета обоев',
          page: (_) => const AppearanceSettingsScreen(),
        ),
        SettingsLinkTile(
          icon: Icons.volume_up_outlined,
          title: 'Озвучка',
          subtitle: _speechState(speech, AppStoreScope.of(context).settings),
          warning: !speech.isAvailable,
          page: (_) => const SpeechSettingsScreen(),
        ),
        SettingsLinkTile(
          icon: Icons.storage_outlined,
          title: 'Данные',
          subtitle: 'Кэш озвучки, сброс прогресса',
          page: (_) => const DataSettingsScreen(),
        ),
      ],
    );
  }

  /// «Сербский голос · обычная скорость».
  static String _speechState(SpeechService speech, AppSettings settings) {
    if (!speech.isAvailable) return 'Сербского голоса нет';
    final voice = speech.readsWithRussianVoice
        ? 'Русский голос'
        : 'Сербский голос';
    final rate = SettingOptions.speechRate
        .where((option) => option.value == settings.speechRate)
        .firstOrNull;

    return rate == null
        ? voice
        : '$voice · ${rate.label.toLowerCase()} скорость';
  }
}

class _Help extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      children: [
        SettingsLinkTile(
          icon: Icons.help_outline,
          title: 'Справка и о приложении',
          subtitle: 'Как это работает, как читать, источники',
          page: (_) => const HelpSettingsScreen(),
        ),
      ],
    );
  }
}

class _Version extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        'Версия ${HelpSettingsScreen.version}',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
