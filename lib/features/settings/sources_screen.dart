import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/settings/help_settings_screen.dart';
import 'package:rec_po_rec/features/settings/photo_credits.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Opens «Источники».
Future<void> openSources(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (context) => const SourcesScreen()));

/// «Источники»: an honest note that nobody who speaks Serbian proofread
/// the dictionary, the open sources with their licenses (ADR 0001,
/// decision 7) and the fonts; «Лицензии» lists every package license.
class SourcesScreen extends StatelessWidget {
  const new({super.key});

  /// Name, what it gives, license, site.
  static const List<(String, String, String, String?)> dictionarySources = [
    (
      'srLex 1.3',
      'Морфологический словарь сербского: формы, род, частотность',
      'CC BY-SA 4.0',
      'Репозиторий CLARIN.SI',
    ),
    (
      'Английский Викисловарь, раздел «сербохорватский»',
      'Ударения, вид глагола, сверка форм',
      'CC BY-SA 4.0',
      'en.wiktionary.org',
    ),
    (
      'Русский Викисловарь',
      'Толкования для русских переводов',
      'CC BY-SA 4.0',
      'ru.wiktionary.org',
    ),
    (
      'Tatoeba',
      'Примеры предложений с переводом и часть фраз. Автор и номер каждого '
          'предложения и перевода указаны в данных словаря у этого примера '
          'или фразы',
      'CC BY 2.0 FR',
      'tatoeba.org',
    ),
    (
      'Частотный список по субтитрам OpenSubtitles',
      'Разговорная частотность слов',
      'CC BY-SA 4.0',
      null,
    ),
    (
      'Английский Викигид, разговорник',
      'Фразы',
      'CC BY-SA 4.0',
      'en.wikivoyage.org',
    ),
    (
      'Wikimedia Commons',
      'Фотографии к словам; авторы перечислены ниже',
      'Общественное достояние и CC0',
      'commons.wikimedia.org',
    ),
  ];

  static const fonts = [
    ('Onest', 'Шрифт интерфейса', 'SIL Open Font License 1.1', null),
    ('Lora', 'Шрифт сербских слов', 'SIL Open Font License 1.1', null),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        title: const Text('Источники'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const _Disclaimer(),
          const _Heading('Словарь'),
          const _SourceList(dictionarySources),
          const _Note(
            'Собранная словарная база распространяется на условиях '
            'CC BY-SA 4.0, как требуют лицензии источников.',
          ),
          if (PhotoCredits.all.isNotEmpty) ...[
            const _Heading('Фотографии'),
            const _SourceList(PhotoCredits.all),
          ],
          const _Heading('Шрифты'),
          const _SourceList(fonts),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: RecPoRecApp.title,
              applicationVersion: HelpSettingsScreen.version,
            ),
            child: const Text('Лицензии'),
          ),
        ],
      ),
    );
  }
}

typedef _Source = (String name, String use, String license, String? site);

class _Disclaimer extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.falseFriendContainer,
        borderRadius: Panel.borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Словарь собран из открытых данных автоматически. Носитель языка '
          'его не вычитывал, а русские переводы составлены по толкованиям '
          'Викисловаря, поэтому ошибки возможны. Заметили ошибку — отметьте '
          'её в меню карточки слова: «Пометить ошибку».',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.falseFriend),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SourceList extends StatelessWidget {
  const new(this.sources);

  final List<_Source> sources;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, source) in sources.indexed) ...[
            if (index > 0) const Divider(),
            _SourceTile(source),
          ],
        ],
      ),
    );
  }
}

class _SourceTile extends StatelessWidget {
  const new(this.source);

  final _Source source;

  @override
  Widget build(BuildContext context) {
    final (name, use, license, site) = source;

    return ListTile(
      title: Text(name),
      subtitle: Text([use, 'Лицензия: $license', ?site].join('\n')),
    );
  }
}
