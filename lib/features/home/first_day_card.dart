import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/home/open_session.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/numbered_step.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// The home screen before anything is studied: how a word goes from
/// selection to mastered in three steps, and the one button,
/// «Отобрать первые 5 слов». Without new words in the selected categories
/// the button leads to choosing categories instead.
class FirstDayCard extends StatelessWidget {
  const new({required this.plan, this.onChooseCategories, super.key});

  final HomePlan plan;

  /// Opens the «Словарь» tab, where categories are chosen.
  final VoidCallback? onChooseCategories;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return Panel(
      bordered: true,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Heading(),
          const SizedBox(height: 18),
          _Steps(
            masteryDays: settings.masteryThresholdDays,
            portion: plan.progress.portionSize,
          ),
          const SizedBox(height: 22),
          _StartButton(
            first: min(plan.newWords, plan.progress.portionSize),
            onChooseCategories: onChooseCategories,
          ),
          const SizedBox(height: 12),
          _Note(
            plan.newWords == 0
                ? 'В выбранных категориях нет новых слов.'
                : _goalNote(settings.dailyGoal),
          ),
        ],
      ),
    );
  }

  /// «Цель дня — 10 новых слов. Можно поменять в настройках.»
  static String _goalNote(int goal) {
    final words = countText(goal, 'новое слово', 'новых слова', 'новых слов');

    return 'Цель дня — $words. Можно поменять в настройках.';
  }
}

class _Heading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        const CaptionText('Как это работает'),
        Semantics(
          header: true,
          child: Text(
            'Три шага для каждого слова',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ],
    );
  }
}

/// Selection, learning and review in a sentence each.
class _Steps extends StatelessWidget {
  const new({required this.masteryDays, required this.portion});

  final int masteryDays;

  /// Words of the first portion.
  final int portion;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        NumberedStep(
          number: 1,
          title: 'Отбор',
          text:
              'Смотрите новые слова. Знакомые смахиваете, незнакомые берёте '
              'учить — ${countText(portion, 'слово', 'слова', 'слов')} за раз.',
        ),
        const NumberedStep(
          number: 2,
          title: 'Заучивание',
          text: 'Вспоминаете слово, пока не запомните.',
        ),
        NumberedStep(
          number: 3,
          title: 'Повторение',
          text:
              'Слово возвращается через 30 минут, 3 часа, день, 5 дней… '
              'Когда пауза дойдёт до ${daysText(masteryDays)}, слово освоено.',
        ),
      ],
    );
  }
}

/// «Отобрать первые 5 слов», or «Выбрать категории» when there are no new
/// words to select.
class _StartButton extends StatelessWidget {
  const new({required this.first, required this.onChooseCategories});

  /// Words of the first portion; 0 when there are no new words.
  final int first;

  final VoidCallback? onChooseCategories;

  @override
  Widget build(BuildContext context) {
    if (first == 0) {
      return FilledButton(
        onPressed: onChooseCategories,
        child: const Text('Выбрать категории'),
      );
    }
    return FilledButton(
      onPressed: () => openSession(context, SessionMode.newWords),
      child: Text(
        first == 1
            ? 'Отобрать первое слово'
            : 'Отобрать первые ${countText(first, 'слово', 'слова', 'слов')}',
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
