import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';

/// «Такое слово уже есть в словаре» with «Открыть» for the word that is
/// already there.
class DuplicateWarning extends StatelessWidget {
  const new({required this.word, super.key});

  /// The word with the same Serbian text.
  final Word word;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      liveRegion: true,
      child: RoundedPanel(
        color: scheme.primaryContainer,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
        child: Row(
          spacing: 12,
          children: [
            Icon(Icons.info_outline, color: scheme.onPrimaryContainer),
            Expanded(child: _Message(word: word)),
            _OpenButton(wordId: word.id),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          'Такое слово уже есть в словаре',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          '«${word.serbian}» — ${word.translation}. Откройте его или '
          'сохраните своё',
          style: TextStyle(fontSize: 13, height: 1.4, color: color),
        ),
      ],
    );
  }
}

class _OpenButton extends StatelessWidget {
  const new({required this.wordId});

  final String wordId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilledButton(
      onPressed: () => openWordDetails(context, wordId),
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 44),
        backgroundColor: scheme.surfaceContainerLowest,
        foregroundColor: scheme.onPrimaryContainer,
      ),
      child: const Text('Открыть'),
    );
  }
}
