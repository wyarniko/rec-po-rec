import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/word_details_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';

import 'dictionary_test_app.dart';

// Photos of words (`docs/product/dictionary.md`, «Свои слова и правки»):
// an own word takes one from the gallery, a built-in word can replace its
// shipped photo.

const _shipped = 'assets/images/words/voda.jpg';

/// [voda] with a shipped photo.
final _vodaWithPhoto = Word(
  id: voda.id,
  serbian: voda.serbian,
  translation: voda.translation,
  frequencyRank: voda.frequencyRank,
  partOfSpeech: voda.partOfSpeech,
  gender: voda.gender,
  imageAsset: _shipped,
  categoryIds: voda.categoryIds,
);

/// An own word with the photo at [photo].
Word _ownWord({String? photo}) => Word(
  id: 'own-slovo',
  serbian: 'slovo',
  translation: 'буква',
  frequencyRank: 1,
  imageAsset: photo,
  isCustom: true,
);

Finder _photo(String path) => find.byWidgetPredicate(
  (widget) => widget is WordImage && widget.path == path,
);

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _openMenuItem(WidgetTester tester, String item) async {
  await tester.tap(find.byTooltip('Ещё'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
  await tester.pumpAndSettle();
}

/// A store with the own word [word] saved.
Future<AppStore> _storeWith(Word word) async {
  final store = await loadStore();
  await store.saveCustomWord(word);

  return store;
}

void main() {
  late FakePhotoStorage photos;

  setUp(() => photos = FakePhotoStorage());

  group('Photo of an own word', () {
    testWidgets('comes from the gallery and is saved with the word', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen(), photos: photos);
      await tester.enterText(fieldLabeled('Сербское слово'), 'slovo');
      await tester.enterText(fieldLabeled('Перевод'), 'буква');
      expect(find.text('Необязательно · поможет запомнить'), findsOneWidget);

      photos.picks.add('/photos/own-1.jpg');
      await _tap(tester, 'Картинка из галереи');

      expect(_photo('/photos/own-1.jpg'), findsOneWidget);
      expect(find.text('Выбрать из галереи'), findsOneWidget);
      expect(find.text('Убрать'), findsOneWidget);

      await _tap(tester, 'Сохранить');

      final word = store.catalog.words.singleWhere((word) => word.isCustom);
      expect(word.imageAsset, '/photos/own-1.jpg');
      expect(photos.pickedFor, [word.id]);
      expect(photos.deleted, isEmpty);
    });

    testWidgets('stays empty when the gallery is closed', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen(), photos: photos);

      await _tap(tester, 'Картинка из галереи');

      expect(find.byType(WordImage), findsNothing);
      expect(find.text('Картинка из галереи'), findsOneWidget);
    });

    testWidgets('replaced, the old photo is deleted on save', (tester) async {
      final store = await _storeWith(_ownWord(photo: '/photos/old.jpg'));
      final word = store.catalog.wordById('own-slovo');
      await pumpScreen(
        tester,
        store,
        WordEditorScreen(word: word),
        photos: photos,
      );
      expect(_photo('/photos/old.jpg'), findsOneWidget);

      photos.picks.add('/photos/new.jpg');
      await _tap(tester, 'Выбрать из галереи');
      expect(_photo('/photos/new.jpg'), findsOneWidget);
      expect(photos.deleted, isEmpty);
      await _tap(tester, 'Сохранить');

      expect(
        store.catalog.wordById('own-slovo')?.imageAsset,
        '/photos/new.jpg',
      );
      expect(photos.deleted, ['/photos/old.jpg']);
    });

    testWidgets('«Убрать» saves the word without a photo', (tester) async {
      final store = await _storeWith(_ownWord(photo: '/photos/old.jpg'));
      await pumpScreen(
        tester,
        store,
        WordEditorScreen(word: store.catalog.wordById('own-slovo')),
        photos: photos,
      );

      await _tap(tester, 'Убрать');
      expect(find.byType(WordImage), findsNothing);
      expect(find.text('Картинка из галереи'), findsOneWidget);
      await _tap(tester, 'Сохранить');

      expect(store.catalog.wordById('own-slovo')?.imageAsset, isNull);
      expect(photos.deleted, ['/photos/old.jpg']);
    });

    testWidgets('chosen and not saved, the copies are deleted', (tester) async {
      final store = await _storeWith(_ownWord(photo: '/photos/old.jpg'));
      await pumpScreen(
        tester,
        store,
        WordEditorScreen(word: store.catalog.wordById('own-slovo')),
        photos: photos,
      );
      photos.picks.addAll(['/photos/a.jpg', '/photos/b.jpg']);
      await _tap(tester, 'Выбрать из галереи');
      await _tap(tester, 'Выбрать из галереи');
      expect(_photo('/photos/b.jpg'), findsOneWidget);

      await tester.tap(find.byTooltip('Закрыть без сохранения'));
      await tester.pumpAndSettle();

      expect(find.byType(WordEditorScreen), findsNothing);
      expect(
        photos.deleted,
        unorderedEquals(['/photos/a.jpg', '/photos/b.jpg']),
      );
      expect(
        store.catalog.wordById('own-slovo')?.imageAsset,
        '/photos/old.jpg',
      );
    });

    testWidgets('is deleted with the word', (tester) async {
      final store = await _storeWith(_ownWord(photo: '/photos/old.jpg'));
      await pumpScreen(
        tester,
        store,
        const WordDetailsScreen(wordId: 'own-slovo'),
        photos: photos,
      );
      expect(_photo('/photos/old.jpg'), findsOneWidget);

      await _openMenuItem(tester, 'Удалить');
      await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
      await tester.pumpAndSettle();

      expect(store.catalog.wordById('own-slovo'), isNull);
      expect(photos.deleted, ['/photos/old.jpg']);
    });
  });

  group('Photo of a built-in word', () {
    testWidgets('is replaced by an own photo until «Вернуть исходное»', (
      tester,
    ) async {
      final store = await loadStore(words: [_vodaWithPhoto]);
      await pumpScreen(
        tester,
        store,
        const WordDetailsScreen(wordId: 'voda'),
        photos: photos,
      );
      expect(_photo(_shipped), findsOneWidget);

      await _openMenuItem(tester, 'Править');
      expect(_photo(_shipped), findsOneWidget);
      // The shipped photo can be replaced, not taken away.
      expect(find.text('Убрать'), findsNothing);
      photos.picks.add('/photos/voda-1.jpg');
      await _tap(tester, 'Выбрать из галереи');
      expect(find.text('Убрать'), findsOneWidget);
      await _tap(tester, 'Сохранить');

      expect(store.catalog.wordById('voda')?.imageAsset, '/photos/voda-1.jpg');
      expect(store.catalog.wordById('voda')?.isEdited, isTrue);
      expect(_photo('/photos/voda-1.jpg'), findsOneWidget);
      expect(photos.deleted, isEmpty);

      await _openMenuItem(tester, 'Вернуть исходное');

      expect(store.catalog.wordById('voda')?.imageAsset, _shipped);
      expect(_photo(_shipped), findsOneWidget);
      expect(photos.deleted, ['/photos/voda-1.jpg']);
    });

    testWidgets('«Убрать» brings back the shipped photo', (tester) async {
      final store = await loadStore(words: [_vodaWithPhoto]);
      await store.saveEdit(
        const WordEdit(
          wordId: 'voda',
          translation: 'вода',
          imagePath: '/photos/voda-1.jpg',
        ),
      );
      await pumpScreen(
        tester,
        store,
        WordEditorScreen(word: store.catalog.wordById('voda')),
        photos: photos,
      );
      expect(_photo('/photos/voda-1.jpg'), findsOneWidget);

      await _tap(tester, 'Убрать');
      expect(_photo(_shipped), findsOneWidget);
      expect(find.text('Убрать'), findsNothing);
      await _tap(tester, 'Сохранить');

      expect(store.catalog.wordById('voda')?.imageAsset, _shipped);
      expect(photos.deleted, ['/photos/voda-1.jpg']);
    });

    testWidgets('an edit of the text keeps the own photo', (tester) async {
      final store = await loadStore(words: [_vodaWithPhoto]);
      await store.saveEdit(
        const WordEdit(wordId: 'voda', imagePath: '/photos/voda-1.jpg'),
      );
      await pumpScreen(
        tester,
        store,
        WordEditorScreen(word: store.catalog.wordById('voda')),
        photos: photos,
      );

      await tester.enterText(fieldLabeled('Перевод'), 'вода, влага');
      await _tap(tester, 'Сохранить');

      final word = store.catalog.wordById('voda');
      expect(word?.translation, 'вода, влага');
      expect(word?.imageAsset, '/photos/voda-1.jpg');
      expect(photos.deleted, isEmpty);
    });
  });

  group('Word card', () {
    testWidgets('shows the photo, unless the settings say «никогда»', (
      tester,
    ) async {
      final store = await loadStore(words: [_vodaWithPhoto]);
      await pumpScreen(tester, store, const WordDetailsScreen(wordId: 'voda'));
      expect(_photo(_shipped), findsOneWidget);

      await store.updateSettings(
        store.settings.copyWith(imageTiming: ImageTiming.never),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WordImage), findsNothing);
    });
  });
}
