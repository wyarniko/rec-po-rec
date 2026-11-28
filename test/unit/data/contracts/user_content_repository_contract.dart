import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';

import '../fixtures.dart';

const _ownAbc = Word(
  id: 'custom-abc',
  serbian: 'abc',
  translation: 'абв',
  frequencyRank: 100000,
  examples: [Example(serbian: 'abc lj', russian: 'абв ль')],
  imageAsset: '/data/photo.jpg',
  categoryIds: [Category.customWordsId, 'home'],
  isCustom: true,
);

const _ownXyz = Word(
  id: 'custom-xyz',
  serbian: 'xyz',
  translation: 'эюя',
  frequencyRank: 100001,
  categoryIds: ['home'],
  isCustom: true,
);

const _home = Category(
  id: 'home',
  title: 'Дом',
  sortOrder: 2,
  iconName: 'home',
  isCustom: true,
);

const _work = Category(
  id: 'work',
  title: 'Работа',
  sortOrder: 1,
  iconName: 'work',
  isCustom: true,
);

List<Object?> _editFields(WordEdit edit) => [
  edit.wordId,
  edit.translation,
  edit.examples,
  edit.imagePath,
];

List<Object?> _reportFields(ErrorReport report) => [
  report.wordId,
  report.at,
  report.comment,
];

/// Behaviour every [UserContentRepository] shares; [create] builds an empty
/// one.
void userContentRepositoryContract(
  Future<UserContentRepository> Function() create,
) {
  group('UserContentRepository contract', () {
    late UserContentRepository repository;

    setUp(() async => repository = await create());

    test('starts empty', () async {
      expect(await repository.customWords(), isEmpty);
      expect(await repository.customCategories(), isEmpty);
      expect(await repository.extraMemberships(), isEmpty);
      expect(await repository.edits(), isEmpty);
      expect(await repository.hiddenWordIds(), isEmpty);
      expect(await repository.errorReports(), isEmpty);
    });

    _customWords(() => repository);
    _customCategories(() => repository);
    _memberships(() => repository);
    _edits(() => repository);
    _hiddenAndReports(() => repository);
  });
}

void _customWords(UserContentRepository Function() repo) {
  test('reads back own words with every field, in saving order', () async {
    await repo().saveCustomWord(_ownAbc);
    await repo().saveCustomWord(_ownXyz);

    expectSameWords(await repo().customWords(), [_ownAbc, _ownXyz]);
  });

  test('saving an own word again replaces it in place', () async {
    await repo().saveCustomWord(_ownAbc);
    await repo().saveCustomWord(_ownXyz);
    final changed = _ownAbc.copyWith(translation: 'где', categoryIds: ['home']);

    await repo().saveCustomWord(changed);

    expectSameWords(await repo().customWords(), [changed, _ownXyz]);
  });

  test('own words are read back as own', () async {
    await repo().saveCustomWord(voda);

    final words = await repo().customWords();

    expect(words.single.isCustom, isTrue);
    expect(words.single.forms.single.rows.first.values, ['voda', 'abc']);
  });

  test('deleting an own word drops its extra memberships', () async {
    await repo().saveCustomWord(_ownAbc);
    await repo().saveCustomWord(_ownXyz);
    await repo().setMembership(_ownAbc.id, 'work', member: true);
    await repo().setMembership(_ownXyz.id, 'work', member: true);

    await repo().deleteCustomWord(_ownAbc.id);

    expectSameWords(await repo().customWords(), [_ownXyz]);
    expect(await repo().extraMemberships(), {
      _ownXyz.id: {'work'},
    });
  });
}

void _customCategories(UserContentRepository Function() repo) {
  test('lists own categories by sort order, every field', () async {
    await repo().saveCustomCategory(_home);
    await repo().saveCustomCategory(_work);

    final categories = await repo().customCategories();

    expect(categories.map(categoryFields), [
      categoryFields(_work),
      categoryFields(_home),
    ]);
  });

  test('renaming keeps the place; categories are read back as own', () async {
    const first = Category(id: 'a', title: 'A', sortOrder: 0);
    const second = Category(id: 'b', title: 'B', sortOrder: 0);
    await repo().saveCustomCategory(first);
    await repo().saveCustomCategory(second);

    await repo().saveCustomCategory(first.copyWith(title: 'A2'));

    final categories = await repo().customCategories();
    expect(categories.map((category) => category.title), ['A2', 'B']);
    expect(categories.every((category) => category.isCustom), isTrue);
  });

  test('deleting a category removes it from every word', () async {
    await repo().saveCustomCategory(_home);
    await repo().saveCustomCategory(_work);
    await repo().saveCustomWord(_ownAbc);
    await repo().setMembership('voda', 'home', member: true);
    await repo().setMembership('voda', 'work', member: true);

    await repo().deleteCustomCategory('home');

    expect((await repo().customCategories()).map((category) => category.id), [
      'work',
    ]);
    expect((await repo().customWords()).single.categoryIds, [
      Category.customWordsId,
    ]);
    expect(await repo().extraMemberships(), {
      'voda': {'work'},
    });
  });
}

void _memberships(UserContentRepository Function() repo) {
  test('extra memberships are added once and removed', () async {
    await repo().setMembership('voda', 'home', member: true);
    await repo().setMembership('voda', 'home', member: true);
    await repo().setMembership('voda', 'work', member: true);
    await repo().setMembership('ruka', 'home', member: true);

    await repo().setMembership('ruka', 'home', member: false);
    await repo().setMembership('ruka', 'missing', member: false);

    expect(await repo().extraMemberships(), {
      'voda': {'home', 'work'},
    });
  });
}

void _edits(UserContentRepository Function() repo) {
  test('edits keep unset fields empty and can be replaced', () async {
    const translationOnly = WordEdit(wordId: 'voda', translation: 'водица');
    const noExamples = WordEdit(wordId: 'ruka', examples: []);
    await repo().saveEdit(translationOnly);
    await repo().saveEdit(noExamples);
    const replaced = WordEdit(
      wordId: 'voda',
      examples: [Example(serbian: 'abc', russian: 'абв')],
      imagePath: '/data/voda.jpg',
    );

    await repo().saveEdit(replaced);

    final edits = await repo().edits();
    expect(edits.keys, unorderedEquals(['voda', 'ruka']));
    expect(_editFields(edits['voda']!), _editFields(replaced));
    expect(_editFields(edits['ruka']!), _editFields(noExamples));
  });

  test('deleting an edit restores the original', () async {
    await repo().saveEdit(const WordEdit(wordId: 'voda', translation: 'x'));

    await repo().deleteEdit('voda');

    expect(await repo().edits(), isEmpty);
  });
}

void _hiddenAndReports(UserContentRepository Function() repo) {
  test('hidden words can be hidden and restored', () async {
    await repo().setHidden('voda', hidden: true);
    await repo().setHidden('ruka', hidden: true);
    await repo().setHidden('voda', hidden: true);

    await repo().setHidden('ruka', hidden: false);

    expect(await repo().hiddenWordIds(), {'voda'});
  });

  test('error reports: one per word, oldest first, deletable', () async {
    final first = ErrorReport(wordId: 'voda', at: DateTime(2026, 3, 2));
    final second = ErrorReport(
      wordId: 'ruka',
      at: DateTime(2026, 3, 1, 12, 0, 0, 0, 5),
      comment: 'перевод',
    );
    final again = ErrorReport(
      wordId: 'voda',
      at: DateTime(2026, 3, 3),
      comment: 'ударение',
    );
    await repo().addErrorReport(first);
    await repo().addErrorReport(second);
    await repo().addErrorReport(again);

    expect((await repo().errorReports()).map(_reportFields), [
      _reportFields(second),
      _reportFields(again),
    ]);

    await repo().deleteErrorReport('ruka');

    expect((await repo().errorReports()).map(_reportFields), [
      _reportFields(again),
    ]);
  });
}
