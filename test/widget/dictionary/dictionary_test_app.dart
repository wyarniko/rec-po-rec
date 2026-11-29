import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/photo_storage.dart';
import 'package:rec_po_rec/app/photo_storage_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// A clock that stays where the test puts it.
class FixedClock implements Clock {
  new(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

const firstWords = Category(
  id: 'first-words',
  title: 'Первые слова',
  sortOrder: 10,
);
const letters = Category(id: 'letters', title: 'Буквы', sortOrder: 20);
const foodShop = Category(
  id: 'food-shop',
  title: 'Еда и магазин',
  sortOrder: 50,
  groupTitle: 'Быт',
);
const homeRent = Category(
  id: 'home-rent',
  title: 'Дом и аренда',
  sortOrder: 60,
  groupTitle: 'Быт',
);
const basicVerbs = Category(
  id: 'basic-verbs',
  title: 'Базовые глаголы',
  sortOrder: 70,
);
const falseFriends = Category(
  id: 'false-friends',
  title: 'Ложные друзья',
  sortOrder: 80,
);

const voda = Word(
  id: 'voda',
  serbian: 'voda',
  translation: 'вода',
  frequencyRank: 1,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['first-words'],
);
const ruka = Word(
  id: 'ruka',
  serbian: 'ruka',
  translation: 'рука',
  frequencyRank: 2,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['first-words'],
);
const injekcija = Word(
  id: 'injekcija',
  serbian: 'injekcija',
  translation: 'укол',
  frequencyRank: 3,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  isTranslationUnverified: true,
  categoryIds: ['home-rent'],
);
const pisati = Word(
  id: 'pisati',
  serbian: 'pisati',
  translation: 'писать',
  frequencyRank: 5,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.imperfective,
  aspectPairId: 'napisati',
  categoryIds: ['basic-verbs'],
);
const napisati = Word(
  id: 'napisati',
  serbian: 'napisati',
  translation: 'написать',
  frequencyRank: 6,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.perfective,
  aspectPairId: 'pisati',
  categoryIds: ['basic-verbs'],
);
const stolica = Word(
  id: 'stolica',
  serbian: 'stolica',
  translation: 'стул',
  frequencyRank: 9,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  isFalseFriend: true,
  categoryIds: ['false-friends'],
);
const letterS = Word(
  id: 'letter-s-caron',
  serbian: 'š',
  translation: 'ш',
  frequencyRank: 18,
  categoryIds: ['letters'],
);

const List<Word> testWords = [
  voda,
  ruka,
  injekcija,
  pisati,
  napisati,
  stolica,
  letterS,
];

const List<Category> testCategories = [
  firstWords,
  letters,
  foodShop,
  homeRent,
  basicVerbs,
  falseFriends,
];

/// A loaded store over the test dictionary, or over [words]; «Первые
/// слова» is chosen for study.
Future<AppStore> loadStore({
  AppSettings settings = const AppSettings(
    selectedCategoryIds: {'first-words'},
  ),
  Clock clock = const SystemClock(),
  List<Word> words = testWords,
}) async {
  final store = AppStore(
    memoryAppServices(
      words: words,
      categories: testCategories,
      settings: settings,
      clock: clock,
    ),
  );
  await store.load();

  return store;
}

/// Shows [screen] pushed over an empty page of the app, so that it can be
/// closed. Own photos go to [photos].
Future<void> pumpScreen(
  WidgetTester tester,
  AppStore store,
  Widget screen, {
  PhotoStorage? photos,
}) async {
  final navigator = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    AppStoreScope(
      store: store,
      child: PhotoStorageScope(
        storage: photos ?? FakePhotoStorage(),
        child: SpeechScope(
          speech: SilentSpeechService(),
          child: MaterialApp(
            theme: AppTheme.light,
            navigatorKey: navigator,
            home: const Scaffold(),
          ),
        ),
      ),
    ),
  );
  navigator.currentState!.push(MaterialPageRoute<void>(builder: (_) => screen));
  await tester.pumpAndSettle();
}

/// Photos without a gallery or files: a pick returns the next of [picks],
/// deletions are recorded.
class FakePhotoStorage extends PhotoStorage {
  new() : super(directory: () async => Directory.systemTemp);

  /// Paths the next picks return; `null` is a pick the person cancelled.
  final picks = <String?>[];

  /// Words the gallery was opened for.
  final pickedFor = <String>[];

  /// Own photos deleted, in order.
  final deleted = <String>[];

  @override
  Future<String?> pick(String wordId) {
    pickedFor.add(wordId);

    return Future.value(picks.isEmpty ? null : picks.removeAt(0));
  }

  @override
  Future<void> delete(String? path) {
    if (path != null && PhotoStorage.isOwn(path)) deleted.add(path);

    return Future.value();
  }
}

/// The text field with [label].
Finder fieldLabeled(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);
