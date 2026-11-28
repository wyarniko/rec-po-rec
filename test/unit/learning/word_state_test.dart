import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/word_state.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  CardProgress card(Direction direction, LearningState state) =>
      CardProgress(key: CardKey(voda.id, direction), state: state);

  LearningState stateOf(LearningState first, LearningState second) => wordState(
    [card(Direction.recognition, first), card(Direction.production, second)],
  );

  group('wordState', () {
    test('1. a learning card makes the word learning', () {
      for (final other in LearningState.values) {
        expect(stateOf(LearningState.learning, other), LearningState.learning);
        expect(stateOf(other, LearningState.learning), LearningState.learning);
      }
    });

    test('2. all cards mastered → mastered', () {
      expect(
        stateOf(LearningState.mastered, LearningState.mastered),
        LearningState.mastered,
      );
    });

    test('3. all cards familiar → familiar', () {
      expect(
        stateOf(LearningState.familiar, LearningState.familiar),
        LearningState.familiar,
      );
    });

    test('4. all cards new → new', () {
      expect(
        stateOf(LearningState.newWord, LearningState.newWord),
        LearningState.newWord,
      );
    });

    test('5. any other mix → reviewing', () {
      const mixes = [
        (LearningState.reviewing, LearningState.reviewing),
        (LearningState.reviewing, LearningState.mastered),
        (LearningState.mastered, LearningState.newWord),
        (LearningState.familiar, LearningState.reviewing),
        (LearningState.newWord, LearningState.familiar),
      ];
      for (final (first, second) in mixes) {
        expect(stateOf(first, second), LearningState.reviewing);
      }
    });

    test('a single card gives its own state', () {
      for (final state in LearningState.values) {
        expect(wordState([card(Direction.production, state)]), state);
      }
    });

    test('no cards means a new word', () {
      expect(wordState(const []), LearningState.newWord);
    });
  });

  group('wordStateOf', () {
    test('a missing card counts as new', () {
      final progress = {
        production(voda): card(Direction.production, LearningState.mastered),
      };

      expect(
        wordStateOf(voda.id, const [Direction.production], progress),
        LearningState.mastered,
      );
      expect(
        wordStateOf(voda.id, Direction.values, progress),
        LearningState.reviewing,
      );
      expect(
        wordStateOf(ruka.id, Direction.values, progress),
        LearningState.newWord,
      );
    });
  });
}
