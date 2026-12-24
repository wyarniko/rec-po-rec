import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';
import 'package:rec_po_rec/features/session/wait_text.dart';

import 'session_test_support.dart';

void main() {
  group('countOf', () {
    test('picks the Russian form for the number', () {
      expect(
        [
          1,
          2,
          4,
          5,
          11,
          12,
          14,
          21,
          22,
          25,
          101,
          111,
        ].map((count) => countOf(count, wordForms)),
        [
          '1 слово',
          '2 слова',
          '4 слова',
          '5 слов',
          '11 слов',
          '12 слов',
          '14 слов',
          '21 слово',
          '22 слова',
          '25 слов',
          '101 слово',
          '111 слов',
        ],
      );
      expect(countOf(0, dayForms), '0 дней');
    });
  });

  group('waitText', () {
    test('counts minutes, hours and days', () {
      expect(waitText(const Duration(seconds: 10)), '1 мин');
      expect(waitText(const Duration(minutes: 15)), '15 мин');
      expect(waitText(const Duration(hours: 2, minutes: 40)), '2 ч 40 мин');
      expect(waitText(const Duration(hours: 3)), '3 ч');
      expect(waitText(const Duration(days: 3, hours: 5)), '3 дня');
    });

    test('names today and tomorrow', () {
      final now = DateTime(2026, 11, 28, 10);

      expect(
        clockText(DateTime(2026, 11, 28, 18, 5), now: now),
        'сегодня около 18:05',
      );
      expect(
        clockText(DateTime(2026, 11, 29, 9), now: now),
        'завтра около 9:00',
      );
      expect(clockText(DateTime(2026, 12, 2, 9), now: now), isNull);
    });
  });

  group('SwipeLabels', () {
    test('put «знаю» on the left unless inverted', () {
      final plain = SwipeLabels.of(LearningPhase.review, inverted: false);
      final inverted = SwipeLabels.of(LearningPhase.review, inverted: true);

      expect((plain.left, plain.right), ('Вспомнил', 'Не вспомнил'));
      expect((inverted.left, inverted.right), ('Не вспомнил', 'Вспомнил'));
      expect(plain.knewOn(SwipeSide.left), isTrue);
      expect(inverted.knewOn(SwipeSide.left), isFalse);
      expect(inverted.sideOf(knew: true), SwipeSide.right);
    });
  });

  group('tellingGrammar', () {
    test('tells apart words with the same translation', () {
      const other = Word(
        id: 'abd',
        serbian: 'abd',
        translation: 'гордость, Вода',
        frequencyRank: 20,
        partOfSpeech: PartOfSpeech.noun,
        gender: Gender.masculine,
      );

      expect(tellingGrammar(voda, const [voda, ruka]), isNull);
      expect(tellingGrammar(voda, const [voda, other]), 'сущ. · ж. р.');
      // The same grammar tells nothing.
      expect(tellingGrammar(other, const [other, ponos]), isNull);
    });
  });

  group('CardAnswer', () {
    test('the third wrong attempt reveals the card', () {
      var answer = const CardAnswer().withMode(AnswerMode.typing);
      for (var i = 0; i < CardAnswer.maxAttempts - 1; i++) {
        answer = answer.afterTyping('abc', AnswerVerdict.wrong);
        expect(answer.isTyping, isTrue);
      }
      answer = answer.afterTyping('abc', AnswerVerdict.wrong);

      expect(answer.revealed, isTrue);
      expect(answer.isWrong, isTrue);
      expect(answer.wrongAttempts, 3);
    });

    test('a right answer after a wrong one is not wrong', () {
      final answer = const CardAnswer()
          .withMode(AnswerMode.typing)
          .afterTyping('abc', AnswerVerdict.wrong)
          .afterTyping('voda', AnswerVerdict.correct);

      expect(answer.revealed, isTrue);
      expect(answer.isWrong, isFalse);
    });

    test('another way of answering keeps the card closed', () {
      final answer = const CardAnswer()
          .withMode(AnswerMode.typing)
          .withMode(AnswerMode.reveal);

      expect(answer.revealed, isFalse);
      expect(answer.isTyping, isFalse);
    });

    test('«Показать ответ» after a wrong attempt keeps the mistake', () {
      final answer = const CardAnswer()
          .withMode(AnswerMode.typing)
          .afterTyping('abc', AnswerVerdict.wrong)
          .reveal();

      expect(answer.revealed, isTrue);
      expect(answer.isWrong, isTrue);
      expect(answer.typed, 'abc');
    });

    test('a picked option decides whether the answer was wrong', () {
      final choosing = const CardAnswer().withMode(
        AnswerMode.choices,
        choices: const [voda, ruka],
      );

      expect(choosing.isChoosing, isTrue);
      expect(choosing.afterChoice(ruka, correct: false).isWrong, isTrue);
      expect(choosing.afterChoice(voda, correct: true).isWrong, isFalse);
    });
  });
}
