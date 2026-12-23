import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/choice_setting_tile.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/swipe_side_tile.dart';

/// «Занятие»: what to recall while learning and on review (the directions),
/// the language of new words on selection, when a word is mastered, strict
/// checking, review from all categories, the side of the «знаю» swipe and
/// the daily limit of new forms (ADR 0004).
class SessionSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final formDrills = AppStoreScope.of(context).settings.formDrills;

    return SettingsSection(
      children: [
        const _DirectionTile(review: false),
        const _DirectionTile(review: true),
        const _SelectionLanguageTile(),
        const _MasteryTile(),
        if (formDrills) const _NewFormsTile(),
        const _StrictCheckTile(),
        const _ReviewAllTile(),
        const SwipeSideTile(),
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

/// «Новых форм в день», shown while the form drills are on.
class _NewFormsTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return ChoiceSettingTile<int>(
      title: 'Новых форм в день',
      value: settings.newFormsPerDay,
      options: SettingOptions.newFormsPerDay,
      describe: SettingOptions.formsText,
      onChanged: (count) =>
          changeSettings(context, (old) => old.copyWith(newFormsPerDay: count)),
    );
  }
}
