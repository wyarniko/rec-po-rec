import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/word_state_text.dart';

/// A word in a list: Serbian in the chosen script, the translation and the
/// state. A tap opens the card; a new or familiar word has «Начать учить»,
/// which sends it to learning.
class WordListTile extends StatelessWidget {
  const new({required this.word, super.key});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);

    return RoundedPanel(
      onTap: () => openWordDetails(context, word.id),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: _WordText(word: word)),
          if (store.canStartLearning(word.id))
            TextButton(
              onPressed: () => store.startLearningWord(word.id),
              child: const Text('Начать учить'),
            )
          else
            const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _WordText extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final settings = store.settings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
          size: SerbianTextSize.body,
          textAlign: TextAlign.start,
        ),
        Text(word.translation, style: const TextStyle(fontSize: 15)),
        WordStateText(store.stateOf(word.id)),
      ],
    );
  }
}
