import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/review_time.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';

/// The state of a word on its card: the icon and name of the state on its
/// tint, with when the word comes to review next. A new or familiar word
/// has «Начать учить».
class WordStateCard extends StatelessWidget {
  const new({required this.wordId, super.key});

  final String wordId;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final state = store.stateOf(wordId);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: WordStateColors.of(context).containerOf(state),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: _StateLine(
                state: state,
                description: _description(store, state),
              ),
            ),
            if (store.canStartLearning(wordId))
              TextButton(
                onPressed: () => store.startLearningWord(wordId),
                child: const Text('Начать учить'),
              ),
          ],
        ),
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

/// The icon of the state beside [_StateTexts].
class _StateLine extends StatelessWidget {
  const new({required this.state, required this.description});

  final LearningState state;

  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Icon(
          WordStateLabels.iconOf(state),
          color: WordStateColors.of(context).foregroundOf(state),
        ),
        Expanded(
          child: _StateTexts(state: state, description: description),
        ),
      ],
    );
  }
}

/// «На повторении» and «Следующее повторение через 3 часа».
class _StateTexts extends StatelessWidget {
  const new({required this.state, required this.description});

  final LearningState state;

  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          WordStateLabels.of(state),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: WordStateColors.of(context).foregroundOf(state),
          ),
        ),
        Text(
          description,
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
