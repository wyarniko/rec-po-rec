import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/direction_settings.dart';
import 'package:rec_po_rec/features/settings/inline_choice.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/swipe_side_setting.dart';

/// «Занятие»: what to recall, how new words are shown on selection,
/// checking and review, the form drills (ADR 0004) and the swipes.
class LessonSettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const SettingsPage(
      title: 'Занятие',
      children: [
        DirectionSettings(),
        SettingsSection(title: 'Отбор', children: [_SelectionLanguage()]),
        SettingsSection(
          title: 'Проверка и повторение',
          children: [_StrictCheck(), _ReviewAll(), _Mastery()],
        ),
        SettingsSection(
          title: 'Тренировка форм',
          children: [_FormDrills(), _NewForms()],
        ),
        SettingsSection(title: 'Жесты', children: [SwipeSideSetting()]),
      ],
    );
  }
}

class _SelectionLanguage extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return InlineChoice<SelectionLanguage>(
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

class _StrictCheck extends StatelessWidget {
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

class _ReviewAll extends StatelessWidget {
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

/// «Когда слово освоено, дней»: the mastery threshold.
class _Mastery extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final days = AppStoreScope.of(context).settings.masteryThresholdDays;

    return InlineChoice<int>(
      title: 'Когда слово освоено, дней',
      value: days,
      options: SettingOptions.masteryThreshold,
      note: SettingOptions.masteryNote(days),
      onChanged: (days) => changeSettings(
        context,
        (old) => old.copyWith(masteryThresholdDays: days),
      ),
    );
  }
}

/// «Тренировка форм»: off by default; turning it off keeps the progress.
class _FormDrills extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Тренировать формы'),
      subtitle: const Text('Формы выученных слов — пропуском в предложении'),
      value: AppStoreScope.of(context).settings.formDrills,
      onChanged: (on) =>
          changeSettings(context, (old) => old.copyWith(formDrills: on)),
    );
  }
}

/// «Новых форм в день»: always in view, so that nothing jumps when the
/// drills are turned on.
class _NewForms extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return InlineChoice<int>(
      title: 'Новых форм в день',
      value: settings.newFormsPerDay,
      options: SettingOptions.newFormsPerDay,
      note: settings.formDrills ? null : 'Когда тренировка включена',
      onChanged: settings.formDrills
          ? (count) => changeSettings(
              context,
              (old) => old.copyWith(newFormsPerDay: count),
            )
          : null,
    );
  }
}
