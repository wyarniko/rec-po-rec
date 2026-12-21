import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/repository/settings_repository.dart';

/// Every field of [settings], for deep comparison (`AppSettings` has no
/// `==`).
List<Object?> settingsFields(AppSettings settings) => [
  settings.script,
  settings.showStress,
  settings.imageTiming,
  settings.selectionLanguage,
  settings.learningDirection,
  settings.reviewDirection,
  settings.strictCheck,
  settings.dailyGoal,
  settings.masteryThresholdDays,
  settings.invertSwipes,
  settings.reviewAllCategories,
  settings.autoSpeak,
  settings.speechRate,
  settings.voiceName,
  settings.speechEngine,
  settings.russianVoiceFallback,
  settings.selectedCategoryIds,
  settings.onboardingCompleted,
  settings.notificationsAsked,
  settings.gestureHintShown,
  settings.answerMode,
  settings.formDrills,
  settings.newFormsPerDay,
  settings.wallpaperColors,
];

/// Settings that differ from the defaults in every field.
const changedSettings = AppSettings(
  script: ScriptMode.cyrillicOnly,
  showStress: false,
  imageTiming: ImageTiming.never,
  selectionLanguage: SelectionLanguage.random,
  learningDirection: DirectionMode.both,
  reviewDirection: DirectionMode.randomOne,
  strictCheck: true,
  dailyGoal: 25,
  masteryThresholdDays: 90,
  invertSwipes: true,
  reviewAllCategories: true,
  autoSpeak: true,
  speechRate: 0.75,
  voiceName: 'sr-RS-voice',
  speechEngine: 'com.example.tts',
  russianVoiceFallback: true,
  selectedCategoryIds: {'basic-verbs', 'letters', 'false-friends'},
  onboardingCompleted: true,
  notificationsAsked: true,
  gestureHintShown: true,
  answerMode: AnswerMode.typing,
  formDrills: true,
  newFormsPerDay: 3,
  wallpaperColors: true,
);

/// Behaviour every [SettingsRepository] shares; [create] builds one with
/// nothing saved.
void settingsRepositoryContract(Future<SettingsRepository> Function() create) {
  group('SettingsRepository contract', () {
    late SettingsRepository repository;

    setUp(() async => repository = await create());

    test('loads defaults before anything is saved', () async {
      expect(
        settingsFields(await repository.load()),
        settingsFields(const AppSettings()),
      );
    });

    test('the changed settings differ from the defaults in every field', () {
      final defaults = settingsFields(const AppSettings());

      for (final (index, value) in settingsFields(changedSettings).indexed) {
        expect(value, isNot(defaults[index]), reason: 'field $index');
      }
    });

    test('loads what was saved, every field', () async {
      await repository.save(changedSettings);

      expect(
        settingsFields(await repository.load()),
        settingsFields(changedSettings),
      );
    });

    test(
      'a later save replaces the earlier one, including the voice',
      () async {
        await repository.save(changedSettings);

        await repository.save(const AppSettings(dailyGoal: 5));

        expect(
          settingsFields(await repository.load()),
          settingsFields(const AppSettings(dailyGoal: 5)),
        );
      },
    );
  });
}
