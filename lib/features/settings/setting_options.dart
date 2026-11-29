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
    SettingOption(SelectionLanguage.serbian, 'Сербский'),
    SettingOption(SelectionLanguage.russian, 'Русский'),
    SettingOption(SelectionLanguage.random, 'Случайно'),
  ];

  static const List<SettingOption<DirectionMode>> direction = [
    SettingOption(
      DirectionMode.recognition,
      'Узнавание',
      description: 'Показано сербское слово, вспомнить перевод',
    ),
    SettingOption(
      DirectionMode.production,
      'Воспроизведение',
      description: 'Показан перевод, вспомнить сербское слово',
    ),
    SettingOption(
      DirectionMode.both,
      'Оба направления',
      description: 'Карточек вдвое больше',
    ),
    SettingOption(
      DirectionMode.randomOne,
      'Одно случайное',
      description: 'У каждого слова своё',
    ),
  ];

  static const _masteryDays = [30, 60, 90, 120, 180];

  static const List<SettingOption<double>> speechRate = [
    SettingOption(0.35, 'Медленная'),
    SettingOption(0.5, 'Обычная'),
    SettingOption(0.65, 'Быстрая'),
  ];

  static List<SettingOption<int>> get dailyGoal => [
    for (final option in GoalOption.all)
      SettingOption(
        option.goal,
        countText(option.goal, 'новое слово', 'новых слова', 'новых слов'),
        description: option.title,
      ),
  ];

  static List<SettingOption<int>> get masteryThreshold => [
    for (final days in _masteryDays) SettingOption(days, daysText(days)),
  ];
}
