import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// A clock the test moves by hand.
class FixedClock implements Clock {
  new(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

/// Speech with one Serbian voice that remembers what it was asked to say
/// and to prepare, and how often it was stopped.
class RecordingSpeech extends SilentSpeechService {
  final spoken = <String>[];

  final prepared = <String>[];

  int stops = 0;

  @override
  bool get isAvailable => true;

  @override
  List<SpeechVoice> get voices => const [
    SpeechVoice(name: 'sr-test-voice', locale: 'sr-RS'),
  ];

  @override
  Future<void> speak(String latin, {double rate = 0.5, String? voiceName}) {
    spoken.add(latin);

    return Future.value();
  }

  @override
  Future<void> prepare(String latin, {double rate = 0.5, String? voiceName}) {
    prepared.add(latin);

    return Future.value();
  }

  @override
  Future<void> stop() {
    stops += 1;

    return Future.value();
  }
}

/// Saturday, 28 November 2026, 10:00.
final testNow = DateTime(2026, 11, 28, 10);

const firstWords = Category(
  id: 'first-words',
  title: 'Первые слова',
  sortOrder: 10,
);
const greetings = Category(
  id: 'greetings',
  title: 'Приветствия и вежливость',
  sortOrder: 30,
);
const falseFriends = Category(
  id: 'false-friends',
  title: 'Ложные друзья',
  sortOrder: 80,
);

/// Out of order on purpose: the catalog sorts them.
const List<Category> testCategories = [falseFriends, greetings, firstWords];

const testWords = [
  Word(
    id: 'voda',
    serbian: 'voda',
    translation: 'вода',
    frequencyRank: 1,
    categoryIds: ['first-words'],
  ),
  Word(
    id: 'ruka',
    serbian: 'ruka',
    translation: 'рука',
    frequencyRank: 2,
    categoryIds: ['first-words'],
  ),
  Word(
    id: 'dobar-dan',
    serbian: 'Dobar dan',
    translation: 'добрый день',
    frequencyRank: 3,
    categoryIds: ['greetings'],
  ),
  Word(
    id: 'slovo',
    serbian: 'slovo',
    translation: 'буква',
    frequencyRank: 4,
    categoryIds: ['false-friends'],
  ),
  Word(
    id: 'ponos',
    serbian: 'ponos',
    translation: 'гордость',
    frequencyRank: 5,
    categoryIds: ['false-friends'],
  ),
  Word(
    id: 'stolica',
    serbian: 'stolica',
    translation: 'стул',
    frequencyRank: 6,
    categoryIds: ['false-friends'],
  ),
];

/// Settings after the onboarding, with the default categories.
const onboarded = AppSettings(onboardingCompleted: true);

/// A loaded store over the test dictionary with the given stored state.
Future<AppStore> testStore({
  AppSettings settings = onboarded,
  List<CardProgress> progress = const [],
  List<AnswerLogEntry> log = const [],
  Clock? clock,
  List<Category> categories = testCategories,
  List<Word> words = testWords,
  Map<String, List<FormSentence>> formSentences = const {},
}) async {
  final services = memoryAppServices(
    words: words,
    categories: categories,
    formSentences: formSentences,
    settings: settings,
    clock: clock ?? FixedClock(testNow),
  );
  await services.progress.save(progress, log: log);
  final store = AppStore(services);
  await store.load();

  return store;
}

/// The production card of [wordId] in [state].
CardProgress card(String wordId, LearningState state, {DateTime? dueAt}) =>
    CardProgress(
      key: CardKey(wordId, Direction.production),
      state: state,
      reviewNumber: state == LearningState.reviewing ? 1 : 0,
      dueAt: dueAt,
    );

/// An answer of [wordId] at [at]; [memorized] makes it count toward the
/// daily goal.
AnswerLogEntry answer(
  String wordId,
  DateTime at, {
  LearningPhase phase = LearningPhase.learning,
  bool memorized = false,
}) => AnswerLogEntry(
  at: at,
  card: CardKey(wordId, Direction.production),
  phase: phase,
  knew: true,
  stateBefore: memorized ? LearningState.learning : null,
  stateAfter: memorized ? LearningState.reviewing : null,
);

/// A phone-sized screen, reset after the test.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Shows [screen] in the app theme with [store] and [speech] above the
/// navigator, as the app root does.
Future<void> pumpScreen(
  WidgetTester tester,
  AppStore store,
  Widget screen, {
  SpeechService? speech,
}) {
  usePhoneScreen(tester);

  return tester.pumpWidget(
    AppStoreScope(
      store: store,
      child: SpeechScope(
        speech: speech ?? SilentSpeechService(),
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: SafeArea(child: screen)),
        ),
      ),
    ),
  );
}
