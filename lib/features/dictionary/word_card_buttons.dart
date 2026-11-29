import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/word_action.dart';
import 'package:rec_po_rec/features/dictionary/word_actions.dart';

/// «Править» and «Пометить ошибку» of a word card as outlined buttons, in
/// sight rather than in the «⋮» menu (UX audit, D5).
class WordCardButtons extends StatelessWidget {
  const new({required this.word, super.key});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final action in WordAction.buttons)
          OutlinedButton.icon(
            onPressed: () => WordActions.run(context, word, action),
            icon: Icon(action.icon, size: 20),
            label: Text(action.label),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerLowest,
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
          ),
      ],
    );
  }
}
