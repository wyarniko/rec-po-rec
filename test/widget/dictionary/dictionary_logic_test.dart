import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/review_time.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/word_draft.dart';

import 'dictionary_test_app.dart';

// Pure logic of the dictionary screens. It lives next to their widget tests
// because task 07 owns only `test/widget/dictionary/**`.
void main() {
  group('RussianPlural', () {
    test('agrees a noun with the number', () {
      expect(
        [1, 2, 4, 5, 11, 12, 14, 21, 22, 25, 101, 111].map(RussianPlural.words),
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
      expect(RussianPlural.categories(3), '3 категории');
      expect(RussianPlural.categories(0), '0 категорий');
    });
  });

  group('ReviewTime', () {
    final now = DateTime(2026, 11, 28, 10);

    test('says minutes, hours and days until the next review', () {
      String at(Duration left) => ReviewTime.nextReview(now.add(left), now);

      expect(
        at(const Duration(minutes: 30)),
        'Следующее повторение через 30 минут',
      );
      expect(at(const Duration(seconds: 20)), contains('через 1 минуту'));
      expect(at(const Duration(hours: 3)), contains('через 3 часа'));
      expect(at(const Duration(days: 1)), contains('через 1 день'));
      expect(at(const Duration(days: 5)), contains('через 5 дней'));
    });

    test('a review whose time has come is due now', () {
      expect(
        ReviewTime.nextReview(now.subtract(const Duration(hours: 1)), now),
        'Пора повторить',
      );
    });
  });

  group('CategorySection.split', () {
    test('runs share a card, a group gathers its categories', () {
      const own = Category(
        id: 'own',
        title: 'На работе',
        sortOrder: 10,
        isCustom: true,
      );
      const ownWords = Category(
        id: Category.customWordsId,
        title: 'Свои слова',
        sortOrder: 1 << 30,
      );
      final sections = CategorySection.split([
        ...testCategories,
        own,
        ownWords,
      ]);

      expect(
        [
          for (final section in sections)
            [for (final category in section.categories) category.id],
        ],
        [
          ['first-words', 'letters'],
          ['food-shop', 'home-rent'],
          ['basic-verbs', 'false-friends'],
          ['own', Category.customWordsId],
        ],
      );
      expect(sections.map((section) => section.groupTitle), [
        null,
        'Быт',
        null,
        null,
      ]);
      expect(sections.last.isOwn, isTrue);
    });
  });

  group('WordDraft', () {
    test('keeps Serbian text in Latin script without extra spaces', () {
      const draft = WordDraft(
        serbian: '  инјекција ',
        translation: ' укол ',
        examples: [
          Example(serbian: 'abc', russian: 'абв'),
          Example(serbian: ' ', russian: ''),
        ],
      );

      expect(draft.latin, 'injekcija');
      expect(draft.cleanTranslation, 'укол');
      expect(draft.cleanExamples, [
        const Example(serbian: 'abc', russian: 'абв'),
      ]);
    });

    test('checks the fields', () {
      expect(WordDraft.serbianError(' '), 'Введите сербское слово');
      expect(WordDraft.serbianError('slovo'), isNull);
      expect(WordDraft.serbianError('слово'), isNull);
      expect(WordDraft.serbianError('ый'), 'Только буквы сербского алфавита');
      expect(WordDraft.translationError(''), 'Введите перевод');
      expect(WordDraft.exampleError('', ''), isNull);
      expect(WordDraft.exampleError('', 'абв'), isNotNull);
      expect(WordDraft.exampleTranslationError('', 'abc'), isNotNull);
      expect(WordDraft.exampleTranslationError('абв', 'abc'), isNull);
    });

    test('an own word goes to the chosen categories', () {
      const draft = WordDraft(serbian: 'slovo', translation: 'буква');
      final word = draft.toCustomWord(
        id: 'own-slovo',
        categoryIds: [Category.customWordsId],
      );

      expect(word.isCustom, isTrue);
      expect(word.serbian, 'slovo');
      expect(word.categoryIds, [Category.customWordsId]);
      expect(word.frequencyRank, WordDraft.customRank);
    });

    test('an unchanged built-in word needs no edit', () {
      const same = WordDraft(serbian: 'voda', translation: 'вода');
      const changed = WordDraft(serbian: 'voda', translation: 'вода, влага');

      expect(same.sameAs(voda), isTrue);
      expect(changed.sameAs(voda), isFalse);
      expect(changed.toEdit('voda').translation, 'вода, влага');
    });
  });
}
