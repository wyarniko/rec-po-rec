import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/review_time.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/word_state_dot.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';

/// The state of a word on its card, with when it comes to review next. A
/// new or familiar word has «Начать учить».
class WordStateCard extends StatelessWidget {
  const new({required this.wordId, super.key});

  static const _titleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  final String wordId;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final state = store.stateOf(wordId);

    return RoundedPanel(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
      child: Row(
        spacing: 12,
        children: [
          WordStateDot(state, size: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(WordStateLabels.of(state), style: _titleStyle),
                MutedText(_description(store, state)),
              ],
            ),
          ),
          if (store.canStartLearning(wordId))
            TextButton(
              onPressed: () => store.startLearningWord(wordId),
              child: const Text('Начать учить'),
            ),
        ],
      ),
    );
  }

  String _description(AppStore store, LearningState state) {
    final next = state == LearningState.reviewing
        ? store.nextReviewOf(wordId)
        : null;

    return next == null
        ? WordStateLabels.descriptions[state]!
        : ReviewTime.nextReview(next, store.now());
  }
}
