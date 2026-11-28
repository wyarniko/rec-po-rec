import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/memory/memory_dictionary_repository.dart';
import 'package:rec_po_rec/data/memory/memory_user_content_repository.dart';
import 'package:rec_po_rec/domain/catalog/user_content_snapshot.dart';
import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import '../data/fixtures.dart';

// Built-in words, deliberately not in rank order.
const List<Word> _builtInWords = [ponos, voda, napisati, dobarDan, pisati];

const List<Category> _builtInCategories = [falseFriends, firstWords, verbs];

const _ownAbc = Word(
  id: 'custom-abc',
  serbian: 'abc',
  translation: 'абв',
  frequencyRank: 1000,
  categoryIds: [Category.customWordsId],
  isCustom: true,
);

const _ownVoda = Word(
  id: 'custom-voda',
  serbian: 'Voda',
  translation: 'вода',
  frequencyRank: 1001,
  isCustom: true,
);

const _home = Category(id: 'home', title: 'Дом', sortOrder: 2, isCustom: true);

const _work = Category(
  id: 'work',
  title: 'Работа',
  sortOrder: 1,
  isCustom: true,
);

WordCatalog _catalog([
  UserContentSnapshot user = const UserContentSnapshot(),
]) => WordCatalog(
  builtInWords: _builtInWords,
  builtInCategories: _builtInCategories,
  userContent: user,
);

List<String> _ids(Iterable<Word> words) => [for (final word in words) word.id];

void main() {
  group('words', () {
    test('built-in words by rank, then own words in their order', () {
      final catalog = _catalog(
        const UserContentSnapshot(customWords: [_ownVoda, _ownAbc]),
      );

      expect(_ids(catalog.words), [
        'voda',
        'dobar-dan',
        'pisati',
        'napisati',
        'ponos',
        'custom-voda',
        'custom-abc',
      ]);
    });

    test('hidden words are left out and listed separately', () {
      final catalog = _catalog(
        const UserContentSnapshot(
          hiddenWordIds: {'ponos'},
          edits: {'ponos': WordEdit(wordId: 'ponos', translation: 'честь')},
        ),
      );

      expect(_ids(catalog.words), isNot(contains('ponos')));
      expect(catalog.wordById('ponos'), isNull);
      expect(catalog.wordCount(falseFriends.id), 0);
      expect(catalog.hiddenWords.single.translation, 'честь');
    });

    test('wordById finds built-in and own words', () {
      final catalog = _catalog(
        const UserContentSnapshot(customWords: [_ownAbc]),
      );

      expect(catalog.wordById('voda')?.translation, 'вода');
      expect(catalog.wordById('custom-abc')?.isCustom, isTrue);
      expect(catalog.wordById('missing'), isNull);
    });

    test('an own word cannot take the id of a built-in word', () {
      const clash = Word(
        id: 'voda',
        serbian: 'abc',
        translation: 'абв',
        frequencyRank: 1,
        isCustom: true,
      );

      final catalog = _catalog(const UserContentSnapshot(customWords: [clash]));

      expect(catalog.wordById('voda')?.serbian, 'voda');
      expect(_ids(catalog.words).where((id) => id == 'voda'), hasLength(1));
    });
  });

  group('edits', () {
    test('an edit wins over the shipped values and marks the word', () {
      const edit = WordEdit(
        wordId: 'voda',
        translation: 'водица',
        examples: [Example(serbian: 'abc', russian: 'абв')],
        imagePath: '/data/voda.jpg',
      );

      final word = _catalog(const UserContentSnapshot(edits: {'voda': edit}))
          .wordById('voda')!;

      expect(word.translation, 'водица');
      expect(word.examples, edit.examples);
      expect(word.imageAsset, '/data/voda.jpg');
      expect(word.isEdited, isTrue);
      expect(word.forms, voda.forms);
    });

    test('fields the edit leaves unset keep the shipped values', () {
      final word = _catalog(
        const UserContentSnapshot(
          edits: {'voda': WordEdit(wordId: 'voda', translation: 'водица')},
        ),
      ).wordById('voda')!;

      expect(word.examples, voda.examples);
      expect(word.imageAsset, voda.imageAsset);
    });

    test('an edit can remove all examples', () {
      final word = _catalog(
        const UserContentSnapshot(
          edits: {'voda': WordEdit(wordId: 'voda', examples: [])},
        ),
      ).wordById('voda')!;

      expect(word.examples, isEmpty);
      expect(word.translation, 'вода');
    });

    test('words without an edit are not marked', () {
      expect(_catalog().wordById('voda')!.isEdited, isFalse);
    });
  });

  group('categories', () {
    test('built-in by sort order, then own, then "Свои слова"', () {
      final catalog = _catalog(
        const UserContentSnapshot(customCategories: [_home, _work]),
      );

      expect(catalog.categories.map((category) => category.id), [
        'first-words',
        'basic-verbs',
        'false-friends',
        'work',
        'home',
        Category.customWordsId,
      ]);
      expect(catalog.categories.last.title, 'Свои слова');
    });

    test('"Свои слова" is there with no own words', () {
      final catalog = WordCatalog(
        builtInWords: const [],
        builtInCategories: const [],
      );

      expect(catalog.categories.single.id, Category.customWordsId);
      expect(catalog.wordCount(Category.customWordsId), 0);
    });

    test('a dictionary may name "Свои слова"; it stays last', () {
      const named = Category(
        id: Category.customWordsId,
        title: 'Мои',
        sortOrder: 0,
      );

      final catalog = WordCatalog(
        builtInWords: const [],
        builtInCategories: const [named, verbs],
      );

      expect(catalog.categories.map((category) => category.title), [
        'Базовые глаголы',
        'Мои',
      ]);
    });

    test('an own category cannot take the id of a built-in one', () {
      const clash = Category(id: 'basic-verbs', title: 'X', sortOrder: 0);

      final catalog = _catalog(
        const UserContentSnapshot(customCategories: [clash]),
      );

      expect(catalog.categoryById('basic-verbs')?.title, 'Базовые глаголы');
      expect(catalog.categories, hasLength(4));
    });
  });

  group('category membership', () {
    test('words of a category in catalog order, with their count', () {
      final catalog = _catalog();

      expect(_ids(catalog.wordsIn('first-words')), ['voda', 'pisati']);
      expect(catalog.wordCount('first-words'), 2);
      expect(catalog.wordsIn('missing'), isEmpty);
      expect(catalog.wordCount('missing'), 0);
    });

    test('extra memberships add words to categories', () {
      final catalog = _catalog(
        const UserContentSnapshot(
          customCategories: [_home],
          customWords: [_ownAbc],
          extraMemberships: {
            'voda': {'home', 'first-words'},
            'custom-abc': {'home'},
          },
        ),
      );

      expect(_ids(catalog.wordsIn('home')), ['voda', 'custom-abc']);
      expect(catalog.wordById('voda')!.categoryIds, ['first-words', 'home']);
      expect(catalog.wordById('custom-abc')!.categoryIds, [
        Category.customWordsId,
        'home',
      ]);
    });

    test('memberships of categories that do not exist are ignored', () {
      final catalog = _catalog(
        const UserContentSnapshot(
          extraMemberships: {
            'voda': {'deleted'},
          },
        ),
      );

      expect(catalog.wordById('voda')!.categoryIds, ['first-words']);
      expect(catalog.wordsIn('deleted'), isEmpty);
    });

    test('an own word without categories is in "Свои слова"', () {
      final catalog = _catalog(
        const UserContentSnapshot(customWords: [_ownVoda, _ownAbc]),
      );

      expect(_ids(catalog.wordsIn(Category.customWordsId)), [
        'custom-voda',
        'custom-abc',
      ]);
      expect(catalog.wordCount(Category.customWordsId), 2);
    });
  });

  group('aspectPair', () {
    test('finds the other verb of the pair both ways', () {
      final catalog = _catalog();

      expect(catalog.aspectPair('pisati')?.id, 'napisati');
      expect(catalog.aspectPair('napisati')?.id, 'pisati');
    });

    test('a link written on one side only works both ways', () {
      const unlinked = Word(
        id: 'napisati',
        serbian: 'napisati',
        translation: 'написать',
        frequencyRank: 6,
        partOfSpeech: PartOfSpeech.verb,
        aspect: Aspect.perfective,
      );

      final catalog = WordCatalog(
        builtInWords: const [pisati, unlinked],
        builtInCategories: const [],
      );

      expect(catalog.aspectPair('napisati')?.id, 'pisati');
    });

    test('is null without a pair or when the pair is hidden', () {
      expect(_catalog().aspectPair('voda'), isNull);
      expect(_catalog().aspectPair('missing'), isNull);
      expect(
        _catalog(const UserContentSnapshot(hiddenWordIds: {'napisati'}))
            .aspectPair('pisati'),
        isNull,
      );
    });
  });

  group('the same word already exists', () {
    test('compares lower case without surrounding spaces', () {
      final catalog = _catalog(
        const UserContentSnapshot(customWords: [_ownVoda]),
      );

      expect(_ids(catalog.findBySerbian('  VODA ')), ['voda', 'custom-voda']);
      expect(catalog.containsSerbian('dobar DAN'), isTrue);
      expect(catalog.containsSerbian('ruka'), isFalse);
    });

    test('ignores the word being edited', () {
      final catalog = _catalog(
        const UserContentSnapshot(customWords: [_ownAbc]),
      );

      expect(
        catalog.containsSerbian('abc', exceptWordId: 'custom-abc'),
        isFalse,
      );
      expect(catalog.containsSerbian('abc'), isTrue);
    });

    test('takes a fuller normalization when given one', () {
      final catalog = WordCatalog(
        builtInWords: const [voda],
        builtInCategories: const [],
        normalize: (text) => text.trim().toLowerCase().replaceAll('ž', 'z'),
      );

      expect(catalog.containsSerbian('VODA'), isTrue);
      expect(catalog.normalize('žabc'), 'zabc');
    });
  });

  test('load reads the dictionary and the user content', () async {
    final userContent = MemoryUserContentRepository();
    await userContent.saveCustomWord(_ownAbc);
    await userContent.setHidden('ponos', hidden: true);
    await userContent.saveEdit(
      const WordEdit(wordId: 'voda', translation: 'x'),
    );

    final catalog = await WordCatalog.load(
      dictionary: MemoryDictionaryRepository(
        words: _builtInWords,
        categories: _builtInCategories,
      ),
      userContent: userContent,
    );

    expect(_ids(catalog.words), [
      'voda',
      'dobar-dan',
      'pisati',
      'napisati',
      'custom-abc',
    ]);
    expect(catalog.wordById('voda')!.translation, 'x');
    expect(catalog.categories, hasLength(4));
  });
}
