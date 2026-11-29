import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/progress_segments.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// Line under the session tabs: «Отбор · порция» or «Заучивание» with the
/// progress through the portion, or «повторено N слов» in review.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: switch (phase) {
        LearningPhase.selection => _PortionLine(
          label: 'Отбор · порция',
          portion: portion,
        ),
        LearningPhase.learning => _PortionLine(
          label: 'Заучивание',
          portion: portion,
        ),
        LearningPhase.review => _ReviewLine(
          recalled: recalled,
          left: reviewLeft,
        ),
      },
    );
  }
}

class _PortionLine extends StatelessWidget {
  const new({required this.label, required this.portion});

  final String label;

  final ({int done, int total}) portion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      spacing: 12,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: ProgressSegments(done: portion.done, total: portion.total),
        ),
      ],
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const new({required this.recalled, required this.left});

  final int recalled;

  final int left;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final total = recalled + left;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: _Recalled(recalled: recalled, style: style),
            ),
            Text('осталось $left', style: style),
          ],
        ),
        LinearProgressIndicator(
          value: total == 0 ? 0 : recalled / total,
          minHeight: 6,
          borderRadius: const BorderRadius.all(Radius.circular(3)),
          color: scheme.primary,
          backgroundColor: AppPalette.of(context).surface2,
        ),
      ],
    );
  }
}

/// «Повторено N слов».
class _Recalled extends StatelessWidget {
  const new({required this.recalled, required this.style});

  final int recalled;

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Text.rich(
      TextSpan(
        text: 'повторено ',
        children: [
          TextSpan(
            text: countOf(recalled, wordForms),
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      style: style,
    );
  }
}
