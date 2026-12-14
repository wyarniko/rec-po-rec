import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// «Цель дня выполнена» (`docs/product/learning.md`, «Цель дня и
/// перегруз»): today's new words against the target, the streak and
/// tomorrow's reviews. «Готово на сегодня» is the main action; «Ещё 5 новых
/// слов» is offered beside it.
class GoalDoneView extends StatelessWidget {
  const new({
    required this.progress,
    required this.streak,
    required this.reviewsTomorrow,
    required this.onMore,
    required this.onEnough,
    super.key,
  });

  static const newWordForms = ('новое слово', 'новых слова', 'новых слов');

  final DailyProgress progress;

  final Streak streak;

  /// Reviews waiting by the end of tomorrow.
  final int reviewsTomorrow;

  /// «Ещё 5 новых слов».
  final VoidCallback onMore;

  /// «Готово на сегодня»: close the session.
  final VoidCallback onEnough;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: onEnough,
                  icon: const Icon(Icons.close),
                  tooltip: 'Закрыть',
                ),
              ),
            ),
            Expanded(child: _Summary(owner: this)),
            _Buttons(owner: this),
          ],
        ),
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const new({required this.owner});

  final GoalDoneView owner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          FilledButton(
            onPressed: owner.onEnough,
            child: const Text('Готово на сегодня'),
          ),
          FilledButton.tonalIcon(
            onPressed: owner.onMore,
            style: FilledButton.styleFrom(minimumSize: const Size(64, 56))
                .merge(AppTheme.tonal(context)),
            icon: const Icon(Icons.add),
            label: const Text('Ещё 5 новых слов'),
          ),
          Text(
            'Больше слов сегодня — больше повторений завтра',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const new({required this.owner});

  final GoalDoneView owner;

  @override
  Widget build(BuildContext context) {
    final progress = owner.progress;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        spacing: 28,
        children: [
          const _DoneMark(),
          _Message(progress: progress),
          _Outlook(streak: owner.streak, reviews: owner.reviewsTomorrow),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const new({required this.progress});

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final memorized = progress.memorized;

    return Column(
      spacing: 10,
      children: [
        Text('Цель дня выполнена', style: theme.textTheme.headlineSmall),
        Text(
          'Сегодня запомнено $memorized '
          '${pluralOf(memorized, GoalDoneView.newWordForms)} '
          'из ${progress.target}. Они уже ушли на повторение — первое '
          'через 30 минут.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// A ring with a tick: the goal is done.
class _DoneMark extends StatelessWidget {
  const new();

  static const double _size = 160;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 16),
          ),
          child: Icon(Icons.check_rounded, size: 88, color: color),
        ),
      ),
    );
  }
}

/// The streak and tomorrow's reviews.
class _Outlook extends StatelessWidget {
  const new({required this.streak, required this.reviews});

  final Streak streak;

  final int reviews;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        border: Border.all(color: palette.outline),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      child: Column(
        children: [
          _OutlookRow(
            icon: Icons.local_fire_department_outlined,
            color: palette.dontKnow,
            background: palette.dontKnowContainer,
            title: 'Серия продлена: ${countOf(streak.current, dayForms)}',
            subtitle: 'Рекорд — ${countOf(streak.best, dayForms)}',
          ),
          const Divider(indent: 20, endIndent: 20),
          _OutlookRow(
            icon: Icons.event_repeat,
            color: scheme.onPrimaryContainer,
            background: scheme.primaryContainer,
            title: 'Завтра — ${countOf(reviews, reviewForms)}',
            subtitle: 'вместе со словами, запомненными сегодня',
          ),
        ],
      ),
    );
  }
}

class _OutlookRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;

  final Color color;

  final Color background;

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        spacing: 16,
        children: [
          SizedBox.square(
            dimension: 44,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
          ),
          Expanded(
            child: _TwoLines(title: title, subtitle: subtitle),
          ),
        ],
      ),
    );
  }
}

class _TwoLines extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
