import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// «Цель выполнена» (`docs/product/learning.md`, «Цель дня и перегруз»):
/// today's new words against the target, the streak and tomorrow's
/// reviews, with «Ещё 5» and «На сегодня хватит».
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

  /// «Ещё 5».
  final VoidCallback onMore;

  /// «На сегодня хватит» and close.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          FilledButton(onPressed: owner.onMore, child: const Text('Ещё 5')),
          OutlinedButton(
            onPressed: owner.onEnough,
            child: const Text('На сегодня хватит'),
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
          _GoalRing(done: progress.memorized, target: progress.target),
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
        Text('Цель выполнена', style: theme.textTheme.headlineSmall),
        Text(
          'Сегодня запомнено $memorized '
          '${pluralOf(memorized, GoalDoneView.newWordForms)} '
          'из ${progress.target}.\nОни уже ушли на повторение.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _GoalRing extends StatelessWidget {
  const new({required this.done, required this.target});

  static const double _size = 168;

  final int done;

  final int target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: _size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: target == 0 ? 1 : (done / target).clamp(0, 1).toDouble(),
            strokeWidth: 14,
            color: scheme.primary,
            backgroundColor: scheme.primaryContainer,
          ),
          _RingLabel(done: done, target: target),
        ],
      ),
    );
  }
}

/// «10 из 10» inside the ring.
class _RingLabel extends StatelessWidget {
  const new({required this.done, required this.target});

  final int done;

  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '$done',
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.primary,
          ),
        ),
        Text(
          'из $target',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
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
