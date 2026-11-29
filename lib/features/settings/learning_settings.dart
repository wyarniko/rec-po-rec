import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Как учить»: what to recall while learning and on review (the
/// directions), the daily goal, when a word is mastered, the language of
/// new words on selection, strict checking and review from all categories.
class LearningSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSection(
      title: 'Как учить',
      children: [
        _DirectionTile(review: false),
        _DirectionTile(review: true),
        _DailyGoalTile(),
        _MasteryTile(),
        _SelectionLanguageTile(),
        _StrictCheckTile(),
        _ReviewAllTile(),
      ],
    );
  }
}

/// «Что вспоминать при заучивании» or, with [review], «Что вспоминать на
/// повторении»: the learning or the review direction.
class _DirectionTile extends StatelessWidget {
  const new({required this.review});

  final bool review;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return ChoiceSettingTile<DirectionMode>(
      title: review
          ? 'Что вспоминать на повторении'
          : 'Что вспоминать при заучивании',
      value: review ? settings.reviewDirection : settings.learningDirection,
      options: SettingOptions.direction,
      onChanged: (mode) => changeSettings(
        context,
        (old) => review
            ? old.copyWith(reviewDirection: mode)
            : old.copyWith(learningDirection: mode),
      ),
    );
  }
}

class _DailyGoalTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<int>(
      title: 'Цель дня',
      value: AppStoreScope.of(context).settings.dailyGoal,
      options: SettingOptions.dailyGoal,
      describe: SettingOptions.goalText,
      onChanged: (goal) =>
          changeSettings(context, (old) => old.copyWith(dailyGoal: goal)),
    );
  }
}

/// «Когда слово освоено»: the mastery threshold.
class _MasteryTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<int>(
      title: 'Когда слово освоено',
      value: AppStoreScope.of(context).settings.masteryThresholdDays,
      options: SettingOptions.masteryThreshold,
      describe: SettingOptions.masteryText,
      onChanged: (days) => changeSettings(
        context,
        (old) => old.copyWith(masteryThresholdDays: days),
      ),
    );
  }
}

class _SelectionLanguageTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<SelectionLanguage>(
      title: 'Как показывать новые слова',
      value: AppStoreScope.of(context).settings.selectionLanguage,
      options: SettingOptions.selectionLanguage,
      onChanged: (language) => changeSettings(
        context,
        (old) => old.copyWith(selectionLanguage: language),
      ),
    );
  }
}

class _StrictCheckTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Строгая проверка'),
      subtitle: const Text(
        'Ответ без значков над буквами не засчитан: c вместо č — ошибка',
      ),
      value: AppStoreScope.of(context).settings.strictCheck,
      onChanged: (strict) =>
          changeSettings(context, (old) => old.copyWith(strictCheck: strict)),
    );
  }
}

class _ReviewAllTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Повторять из всех категорий'),
      subtitle: const Text('Иначе — только из выбранных'),
      value: AppStoreScope.of(context).settings.reviewAllCategories,
      onChanged: (all) => changeSettings(
        context,
        (old) => old.copyWith(reviewAllCategories: all),
      ),
    );
  }
}
