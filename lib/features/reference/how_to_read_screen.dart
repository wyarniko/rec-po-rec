import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/reference/letter_table.dart';
import 'package:rec_po_rec/features/reference/serbian_letter.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Opens «Как читать».
Future<void> openHowToRead(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (context) => const HowToReadScreen()));

/// «Как читать»: the 30 letters of the Serbian alphabet in both scripts
/// with a hint how each sounds, letters unknown in Russian first.
class HowToReadScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        title: const Text('Как читать'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: const [
          _Intro(),
          _Section(
            title: 'Буквы, которых нет в русском',
            child: LetterTable(
              letters: SerbianLetter.notInRussian,
              showHeader: true,
            ),
          ),
          _Section(
            title: 'Как в русском',
            child: LetterTable(letters: SerbianLetter.asInRussian),
          ),
          _Section(title: 'Склонение прилагательных', child: _Declension()),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: Panel.borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          'Сербское письмо фонетическое: как пишется, так и читается. '
          'Одна буква — один звук, и в латинице, и в кириллице.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          child,
        ],
      ),
    );
  }
}

/// Placeholder: the forms are the same for all adjectives and come with
/// the dictionary data; none are written here by hand.
class _Declension extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Panel(
      child: Text(
        'Прилагательные склоняются по одному образцу. Таблица появится '
        'вместе со словарём.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
