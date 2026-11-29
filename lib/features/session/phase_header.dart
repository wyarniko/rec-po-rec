import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/progress_segments.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// The step of the session in words, with one progress bar under it:
/// «Отбор: выберите 5 слов, чтобы учить · 2 из 5», «Заучивание: запомнено
/// 2 из 5 · ещё 3», «Повторено 4 из 16 · осталось 12».
class PhaseHeader extends StatelessWidget {
  const new({
    required this.phase,
    required this.portion,
    required this.recalled,
    required this.reviewLeft,
    super.key,
  });

  final LearningPhase phase;

  /// Words chosen on selection, or cards memorized in learning.
  final ({int done, int total}) portion;

  /// Cards recalled in this session.
  final int recalled;

  /// Cards left to review.
  final int reviewLeft;

  @override
  Widget build(BuildContext context) {
    final (step, count) = _texts();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _StepLine(step: step, count: count),
          if (phase == LearningPhase.review)
            _ReviewBar(recalled: recalled, left: reviewLeft)
          else
            ProgressSegments(
              done: portion.done,
              total: portion.total,
              showCount: false,
            ),
        ],
      ),
    );
  }

  /// The step in words and the count beside it.
  (String, String) _texts() {
    final (done, total) = (portion.done, portion.total);

    return switch (phase) {
      LearningPhase.selection => (
        'Отбор: выберите ${countOf(total, wordForms)}, чтобы учить',
        '$done из $total',
      ),
      LearningPhase.learning => (
        'Заучивание: запомнено $done из $total',
        'ещё ${total - done}',
      ),
      LearningPhase.review => (
        'Повторено $recalled из ${recalled + reviewLeft}',
        'осталось $reviewLeft',
      ),
    };
  }
}

class _StepLine extends StatelessWidget {
  const new({required this.step, required this.count});

  final String step;

  final String count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            step,
            style: style?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          count,
          style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ReviewBar extends StatelessWidget {
  const new({required this.recalled, required this.left});

  final int recalled;

  final int left;

  @override
  Widget build(BuildContext context) {
    final total = recalled + left;

    return LinearProgressIndicator(
      value: total == 0 ? 0 : recalled / total,
      minHeight: 6,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
      color: Theme.of(context).colorScheme.primary,
      backgroundColor: AppPalette.of(context).outline,
    );
  }
}
