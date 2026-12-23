import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/onboarding/goal_option.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Values offered for the settings chosen from a list, with their labels.
abstract final class SettingOptions {
  static const List<SettingOption<ScriptMode>> script = [
    SettingOption(
      ScriptMode.both,
      'Латиница и кириллица',
      description: 'Латиница крупно, кириллица строкой ниже',
    ),
    SettingOption(ScriptMode.latinOnly, 'Только латиница'),
    SettingOption(ScriptMode.cyrillicOnly, 'Только кириллица'),
  ];

  /// The script in a word, for the first level of the settings.
  static String scriptText(ScriptMode script) => switch (script) {
    ScriptMode.both => 'Оба',
    ScriptMode.latinOnly => 'Латиница',
    ScriptMode.cyrillicOnly => 'Кириллица',
  };

  static const List<SettingOption<ImageTiming>> imageTiming = [
    SettingOption(ImageTiming.immediately, 'Сразу'),
    SettingOption(ImageTiming.withSerbian, 'Вместе с сербским словом'),
    SettingOption(
      ImageTiming.withTranslation,
      'Вместе с переводом',
      description: 'Картинка не подсказывает ответ',
    ),
    SettingOption(ImageTiming.whenExpanded, 'Когда карточка раскрыта'),
    SettingOption(ImageTiming.never, 'Никогда'),
  ];

  static const List<SettingOption<SelectionLanguage>> selectionLanguage = [
    SettingOption(SelectionLanguage.serbian, 'По-сербски'),
    SettingOption(SelectionLanguage.russian, 'По-русски'),
    SettingOption(
      SelectionLanguage.random,
      'Случайно',
      description: 'У каждого слова своё',
    ),
  ];

  /// «Что вспоминать»: the direction of cards in plain words
  /// (воспроизведение, узнавание, оба, одно случайное).
  static const List<SettingOption<DirectionMode>> direction = [
    SettingOption(
      DirectionMode.production,
      'Видите перевод — вспоминаете сербское слово',
    ),
    SettingOption(
      DirectionMode.recognition,
      'Видите сербское слово — вспоминаете перевод',
    ),
    SettingOption(
      DirectionMode.both,
      'И то и другое',
      description: 'У каждого слова две карточки, их вдвое больше',
    ),
    SettingOption(
      DirectionMode.randomOne,
      'Одно из двух',
      description: 'Для каждого слова выбирается случайно',
    ),
  ];

  static const _masteryDays = [30, 60, 90, 120, 180];

  static const _newFormsPerDay = [3, 5, 10, 15];

  /// «Новых форм в день».
  static List<SettingOption<int>> get newFormsPerDay => [
    for (final count in _newFormsPerDay)
      SettingOption(
        count,
        formsText(count),
        description: count == AppSettings.defaultNewFormsPerDay
            ? 'По умолчанию'
            : null,
      ),
  ];

  /// «5 новых форм», for any count, offered or not.
  static String formsText(int count) =>
      countText(count, 'новая форма', 'новые формы', 'новых форм');

  static const List<SettingOption<double>> speechRate = [
    SettingOption(0.35, 'Медленная'),
    SettingOption(0.5, 'Обычная'),
    SettingOption(0.65, 'Быстрая'),
  ];

  static List<SettingOption<int>> get dailyGoal => [
    for (final option in GoalOption.all)
      SettingOption(
        option.goal,
        goalText(option.goal),
        description: option.title,
      ),
  ];

  /// «10 новых слов», for any goal, offered or not.
  static String goalText(int goal) =>
      countText(goal, 'новое слово', 'новых слова', 'новых слов');

  /// «Когда слово освоено»: the pause between reviews that masters it.
  static List<SettingOption<int>> get masteryThreshold => [
    for (final days in _masteryDays)
      SettingOption(
        days,
        daysText(days),
        description: days == const AppSettings().masteryThresholdDays
            ? 'По умолчанию'
            : null,
      ),
  ];

  /// «Когда пауза между повторениями дошла до 60 дней».
  static String masteryText(int days) =>
      'Когда пауза между повторениями дошла до ${daysText(days)}';
}
