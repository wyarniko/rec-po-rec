import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// The hint about swipes over the first card of the first session: a
/// picture of a swipe and that the buttons below do the same. The grade
/// buttons stay lit under the dimmed screen and name both sides; «Понятно»
/// closes the hint for good.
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
    final (title, text) = _coachTexts(owner.phase);

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: _content(context, title: title, text: text),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context, {
    required String title,
    required String text,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        _SwipePicture(labels: owner.labels, cardText: owner.cardText),
        Text(
          text,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Heading and the sentence of the hint in a phase.
(String, String) _coachTexts(LearningPhase phase) => switch (phase) {
  LearningPhase.selection => (
    'Как отбирать слова',
    'Смахните карточку или нажмите кнопку внизу.',
  ),
  LearningPhase.learning => ('Как заучивать слова', _answerFirst),
  LearningPhase.review => ('Как повторять слова', _answerFirst),
};

const _answerFirst =
    'Сначала откройте ответ, потом смахните карточку или нажмите кнопку '
    'внизу.';
