import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/onboarding/goal_option.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Values offered for the settings chosen from a list, with their labels.
abstract final class SettingOptions {
  static const List<SettingOption<ScriptMode>> script = [
    SettingOption(
      ScriptMode.both,
      'Обе',
      description: 'Латиница крупно, кириллица строкой ниже',
    ),
    SettingOption(ScriptMode.latinOnly, 'Латиница'),
    SettingOption(ScriptMode.cyrillicOnly, 'Кириллица'),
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
      'Сербское слово',
      description: 'Видите перевод — вспоминаете слово',
    ),
    SettingOption(
      DirectionMode.recognition,
      'Перевод',
      description: 'Видите сербское слово — вспоминаете перевод',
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

  static const List<SettingOption<double>> speechRate = [
    SettingOption(0.35, 'Медленная'),
    SettingOption(0.5, 'Обычная'),
    SettingOption(0.65, 'Быстрая'),
  ];

  static const _masteryDays = [30, 60, 90, 120, 180];

  static const _newFormsPerDay = [3, 5, 10, 15];

  /// «Новых форм в день».
  static List<SettingOption<int>> get newFormsPerDay =>
      _numbers(_newFormsPerDay);

  /// «Цель дня», new words a day.
  static List<SettingOption<int>> get dailyGoal =>
      _numbers([for (final option in GoalOption.all) option.goal]);

  /// «Слово освоено», days between reviews.
  static List<SettingOption<int>> get masteryThreshold =>
      _numbers(_masteryDays);

  /// «Обычный темп · 70 слов в неделю», for any goal, offered or not.
  static String goalNote(int goal) {
    final offered = GoalOption.all.where((option) => option.goal == goal);
    final title = offered.firstOrNull?.title;
    final perWeek = GoalOption(goal, '').perWeek;

    return title == null ? '$goal в день · $perWeek' : '$title · $perWeek';
  }

  /// «Когда пауза между повторениями дошла до 60 дней».
  static String masteryNote(int days) =>
      'Когда пауза между повторениями дошла до ${daysText(days)}. '
      'По умолчанию — ${const AppSettings().masteryThresholdDays}';

  static List<SettingOption<int>> _numbers(List<int> values) => [
    for (final value in values) SettingOption(value, '$value'),
  ];
}
