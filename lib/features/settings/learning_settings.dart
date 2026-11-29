import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Изучение»: the language on selection, directions, strict checking, the
/// daily goal, the mastery threshold and review from all categories.
class LearningSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsSection(
      title: 'Изучение',
      children: [
        _SelectionLanguageTile(),
        _DirectionTile(review: false),
        _DirectionTile(review: true),
        _StrictCheckTile(),
        _DailyGoalTile(),
        _MasteryTile(),
        _ReviewAllTile(),
      ],
    );
  }
}

class _SelectionLanguageTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<SelectionLanguage>(
      title: 'Язык слова на отборе',
      value: AppStoreScope.of(context).settings.selectionLanguage,
      options: SettingOptions.selectionLanguage,
      onChanged: (language) => changeSettings(
        context,
        (old) => old.copyWith(selectionLanguage: language),
      ),
    );
  }
}

/// «Направление заучивания» or, with [review], «Направление повторения».
class _DirectionTile extends StatelessWidget {
  const new({required this.review});

  final bool review;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return ChoiceSettingTile<DirectionMode>(
      title: review ? 'Направление повторения' : 'Направление заучивания',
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

class _StrictCheckTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Строгая проверка'),
      subtitle: const Text('Латиница без диакритики не засчитывается'),
      value: AppStoreScope.of(context).settings.strictCheck,
      onChanged: (strict) =>
          changeSettings(context, (old) => old.copyWith(strictCheck: strict)),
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
      onChanged: (goal) =>
          changeSettings(context, (old) => old.copyWith(dailyGoal: goal)),
    );
  }
}

class _MasteryTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ChoiceSettingTile<int>(
      title: 'Порог освоения',
      value: AppStoreScope.of(context).settings.masteryThresholdDays,
      options: SettingOptions.masteryThreshold,
      onChanged: (days) => changeSettings(
        context,
        (old) => old.copyWith(masteryThresholdDays: days),
      ),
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
