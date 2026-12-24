import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';

// Serbian text in tests: only words from the docs and artificial strings
// (AGENTS.md).

/// Saturday morning, local time.
final t0 = DateTime(2026, 11, 28, 10);

class FixedClock implements Clock {
  new(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

/// Speech with a Serbian voice that records what it says, what it prepares
/// ahead and how often it is stopped.
class RecordingSpeech extends SilentSpeechService {
  final spoken = <String>[];

  final prepared = <String>[];

  int stops = 0;

  @override
  bool get isAvailable => true;

  @override
  List<SpeechVoice> get voices => const [];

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

const firstWords = Category(
  id: 'first-words',
  title: 'Первые слова',
  sortOrder: 10,
);

const letters = Category(id: 'letters', title: 'Буквы', sortOrder: 20);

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
  stressIndex: 1,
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

const slovo = Word(
  id: 'slovo',
  serbian: 'slovo',
  translation: 'буква',
  frequencyRank: 3,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.neuter,
  isFalseFriend: true,
  categoryIds: ['first-words', 'false-friends'],
);

const ponos = Word(
  id: 'ponos',
  serbian: 'ponos',
  translation: 'гордость',
  frequencyRank: 4,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.masculine,
  isFalseFriend: true,
  categoryIds: ['false-friends'],
);

const stolica = Word(
  id: 'stolica',
  serbian: 'stolica',
  translation: 'стул',
  frequencyRank: 6,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  isFalseFriend: true,
  categoryIds: ['false-friends'],
);

/// An artificial word with a diacritic.
const abc = Word(
  id: 'abc',
  serbian: 'abč',
  translation: 'проверка',
  frequencyRank: 5,
  partOfSpeech: PartOfSpeech.noun,
  categoryIds: ['first-words'],
);

const letterC = Word(
  id: 'letter-c-caron',
  serbian: 'č',
  translation: 'ч',
  frequencyRank: 10,
  categoryIds: ['letters'],
);

const List<Category> categories = [firstWords, letters, falseFriends];

/// Settings of most tests: one category, Latin only, so the Cyrillic line
/// does not repeat the translation of `voda`; the hint about swipes was
/// already seen.
const latinSettings = AppSettings(
  script: ScriptMode.latinOnly,
  selectedCategoryIds: {'first-words'},
  onboardingCompleted: true,
  gestureHintShown: true,
);

/// The learning card of [word] in the default direction.
CardProgress learning(Word word) => CardProgress(
  key: CardKey(word.id, Direction.production),
  state: LearningState.learning,
  lastAnsweredAt: t0.subtract(const Duration(days: 1)),
);

/// A card of [word] on review, due [ago] before [t0].
CardProgress dueCard(
  Word word, {
  int reviewNumber = 2,
  Duration ago = const Duration(hours: 1),
}) => CardProgress(
  key: CardKey(word.id, Direction.production),
  state: LearningState.reviewing,
  reviewNumber: reviewNumber,
  interval: const Duration(minutes: 30),
  dueAt: t0.subtract(ago),
  lastAnsweredAt: t0.subtract(ago + const Duration(minutes: 30)),
);

/// [count] words memorized earlier today, for the daily goal and overload.
List<AnswerLogEntry> memorizedToday(int count) => [
  for (var i = 0; i < count; i++)
    AnswerLogEntry(
      at: t0.subtract(const Duration(hours: 1)),
      card: CardKey('earlier-$i', Direction.production),
      phase: LearningPhase.learning,
      knew: true,
      stateBefore: LearningState.learning,
      stateAfter: LearningState.reviewing,
    ),
];

/// Opens a session over an in-memory store on a phone-sized screen. The
/// screen is pushed from a launcher page with a «Начать» button, so the
/// session can close.
Future<AppStore> pumpSession(
  WidgetTester tester, {
  SessionMode mode = SessionMode.newWords,
  List<Word> words = const [voda, ruka],
  AppSettings settings = latinSettings,
  List<CardProgress> progress = const [],
  List<AnswerLogEntry> log = const [],
  Map<String, List<FormSentence>> formSentences = const {},
  SpeechService? speech,
}) async {
  tester.view
    ..physicalSize = const Size(1170, 2532)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final services = memoryAppServices(
    words: words,
    categories: categories,
    formSentences: formSentences,
    settings: settings,
    clock: FixedClock(t0),
  );
  await services.progress.save(progress, log: log);
  final store = AppStore(services);
  await store.load();
  await tester.pumpWidget(
    AppStoreScope(
      store: store,
      child: SpeechScope(
        speech: speech ?? SilentSpeechService(),
        child: MaterialApp(
          theme: AppTheme.light,
          home: _Launcher(mode: mode),
        ),
      ),
    ),
  );
  await tester.tap(find.text(_Launcher.label));
  await tester.pumpAndSettle();

  return store;
}

/// Flings the session card to [side] and waits for the next card.
Future<void> swipe(WidgetTester tester, SwipeSide side) async {
  await tester.fling(find.byType(SwipeCard), Offset(side.sign * 300, 0), 2000);
  await tester.pumpAndSettle();
}

/// Presses the grade button labelled [label]: the way a swipe grades.
Future<void> grade(WidgetTester tester, String label) async {
  await tester.tap(gradeButton(label));
  await tester.pumpAndSettle();
}

/// The grade button labelled [label].
Finder gradeButton(String label) => find.widgetWithText(FilledButton, label);

/// Whether the grade button labelled [label] can be pressed.
bool gradeEnabled(WidgetTester tester, String label) =>
    tester.widget<FilledButton>(gradeButton(label)).onPressed != null;

/// Opens a closed learning or review card with «Показать ответ».
Future<void> showAnswer(WidgetTester tester) async {
  await tester.tap(find.text('Показать ответ'));
  await tester.pumpAndSettle();
}

/// Picks [label] — «Писать ответ», «Выбирать из четырёх», «Вспоминать про
/// себя» — in the menu of a closed card.
Future<void> chooseWay(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Ещё действия'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// The undo button, shown while there is a grade to undo.
Finder get undoButton => find.byTooltip('Отменить последнюю оценку');

/// Types [text] into the answer field and presses «готово».
Future<void> typeAnswer(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

/// The text in the answer field.
String answerText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

/// The style of the `Text` showing [text].
TextStyle? styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style;

/// The «Начать» button of the page under the session.
Finder get launcher => find.text(_Launcher.label);

class _Launcher extends StatelessWidget {
  const new({required this.mode});

  static const label = 'Начать';

  final SessionMode mode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => SessionScreen(mode: mode),
            ),
          ),
          child: const Text(label),
        ),
      ),
    );
  }
}
