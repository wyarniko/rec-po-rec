import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// The hint about swipes over the first card of the first session: what
/// each side means in this phase, that the buttons below do the same, and
/// where undo is. The grade buttons stay lit under the dimmed screen;
/// «Понятно» closes the hint for good.
class SwipeCoach extends StatelessWidget {
  const new({
    required this.phase,
    required this.labels,
    required this.cardText,
    required this.onDone,
    super.key,
  });

  final LearningPhase phase;

  final SwipeLabels labels;

  /// What the card on screen shows, for the picture of a swipe.
  final Widget cardText;

  /// «Понятно».
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ModalBarrier(color: AppPalette.of(context).scrim),
        ),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 64, 16, 16),
                  child: _CoachCard(owner: this),
                ),
              ),
              _LitButtons(labels: labels),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dialog of the hint.
class _CoachCard extends StatelessWidget {
  const new({required this.owner});

  final SwipeCoach owner;

  @override
  Widget build(BuildContext context) {
    final texts = _coachTexts(owner.phase);

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: texts.title,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: _content(context, texts),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, _CoachTexts texts) {
    final theme = Theme.of(context);
    final labels = owner.labels;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(texts.title, style: theme.textTheme.titleLarge),
        _SwipePicture(labels: labels, cardText: owner.cardText),
        _MeaningRow(labels: labels, knew: true, text: texts.know),
        _MeaningRow(labels: labels, knew: false, text: texts.dontKnow),
        Text(
          texts.footer,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        FilledButton(onPressed: owner.onDone, child: const Text('Понятно')),
      ],
    );
  }
}

/// A tilted card between the two arrows.
class _SwipePicture extends StatelessWidget {
  const new({required this.labels, required this.cardText});

  final SwipeLabels labels;

  final Widget cardText;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 112,
        child: Row(
          spacing: 8,
          children: [
            _Arrow(side: SwipeSide.left, know: labels.knewOn(SwipeSide.left)),
            Expanded(
              child: Center(child: _TiltedCard(child: cardText)),
            ),
            _Arrow(side: SwipeSide.right, know: labels.knewOn(SwipeSide.right)),
          ],
        ),
      ),
    );
  }
}

/// A small card leaning towards a swipe.
class _TiltedCard extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.14,
      child: SizedBox(
        width: 120,
        height: 96,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            border: Border.all(color: AppPalette.of(context).outline),
            borderRadius: const BorderRadius.all(Radius.circular(18)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const new({required this.side, required this.know});

  final SwipeSide side;

  final bool know;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Icon(
      side == SwipeSide.left ? Icons.arrow_back : Icons.arrow_forward,
      size: 32,
      color: know ? palette.know : palette.dontKnowOnContainer,
    );
  }
}

/// «Уже знаю — влево» with what it does.
class _MeaningRow extends StatelessWidget {
  const new({required this.labels, required this.knew, required this.text});

  final SwipeLabels labels;

  /// The row is about the «знаю» swipe.
  final bool knew;

  /// What the swipe does.
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final side = labels.sideOf(knew: knew);
    final (color, background) = knew
        ? (palette.know, palette.knowContainer)
        : (palette.dontKnowOnContainer, palette.dontKnowContainer);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: background,
          child: _Arrow(side: side, know: knew),
        ),
        Expanded(
          child: _texts(context, side: side, color: color),
        ),
      ],
    );
  }

  Widget _texts(
    BuildContext context, {
    required SwipeSide side,
    required Color color,
  }) {
    final style = Theme.of(context).textTheme.bodyLarge;
    final meaning = knew ? labels.know : labels.dontKnow;
    final where = side == SwipeSide.left ? 'влево' : 'вправо';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          '$meaning — $where',
          style: style?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
        Text(text, style: style),
      ],
    );
  }
}

/// The grade buttons above the dim layer: they do what the swipes do.
class _LitButtons extends StatelessWidget {
  const new({required this.labels});

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(40)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          child: ExcludeSemantics(
            child: IgnorePointer(
              child: GradeButtons(
                leftLabel: labels.left,
                rightLabel: labels.right,
                inverted: labels.inverted,
                onPressed: (_) {},
                caption: 'Кнопки дублируют свайпы',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texts of the hint in a phase.
typedef _CoachTexts = ({
  String title,
  String know,
  String dontKnow,
  String footer,
});

const _buttonsNote =
    'Смахивать не обязательно: те же кнопки внизу. Ошиблись — «Отменить» '
    'вверху справа.';

const _answerFirst =
    'Сначала ответьте или откройте карточку, потом оцените. $_buttonsNote';

_CoachTexts _coachTexts(LearningPhase phase) => switch (phase) {
  LearningPhase.selection => (
    title: 'Как отбирать слова',
    know: 'Слово отмечено знакомым и не придёт на заучивание.',
    dontKnow:
        'Наберёте ${const SessionConfig().portionSize} слов — начнётся '
        'заучивание.',
    footer: _buttonsNote,
  ),
  LearningPhase.learning => (
    title: 'Как заучивать слова',
    know: 'Слово уйдёт на повторение: первое — через 30 минут.',
    dontKnow: 'Карточка вернётся в этом же занятии.',
    footer: _answerFirst,
  ),
  LearningPhase.review => (
    title: 'Как повторять слова',
    know: 'Следующее повторение будет через больший срок.',
    dontKnow: 'Слово вернётся в конце занятия, срок станет короче.',
    footer: _answerFirst,
  ),
};
