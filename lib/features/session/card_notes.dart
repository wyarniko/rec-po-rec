import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// Short explanation under the card: why «уже знаю» does not work on a
/// closed false friend, that it works once opened, and «ответьте, затем
/// смахните» on a closed review card. Draws nothing otherwise.
class CardNotes extends StatelessWidget {
  const new({
    required this.card,
    required this.answer,
    required this.labels,
    super.key,
  });

  final SessionCard card;

  final CardAnswer answer;

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    if (card.requiresRevealBeforeKnown) {
      return _FalseFriendNote(answer: answer, labels: labels);
    }
    final closedReview =
        card.phase == LearningPhase.review && answer.mode == null;

    return closedReview
        ? const _Note(
            text: 'Сначала ответьте, затем смахните карточку',
            tone: _Tone.plain,
          )
        : const SizedBox.shrink();
  }
}

class _FalseFriendNote extends StatelessWidget {
  const new({required this.answer, required this.labels});

  final CardAnswer answer;

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    if (answer.revealed) {
      return _Note(
        text:
            'Ложного друга нельзя отсеять вслепую. Перевод открыт — '
            '«${labels.know}» теперь работает.',
        tone: _Tone.know,
      );
    }
    if (!answer.blocked) return const SizedBox.shrink();

    return _Note(
      text:
          'Ложного друга нельзя отсеять вслепую: сначала откройте перевод, '
          'потом «${labels.know}».',
      tone: _Tone.caution,
    );
  }
}

enum _Tone { plain, know, caution }

class _Note extends StatelessWidget {
  const new({required this.text, required this.tone});

  final String text;

  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final (color, background) = switch (tone) {
      _Tone.plain => (theme.colorScheme.onSurfaceVariant, null),
      _Tone.know => (palette.know, palette.knowContainer),
      _Tone.caution => (palette.falseFriend, palette.falseFriendContainer),
    };

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            text,
            textAlign: tone == _Tone.plain ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ),
    );
  }
}
