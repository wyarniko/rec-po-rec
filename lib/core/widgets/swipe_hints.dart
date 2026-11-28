import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Row of swipe meanings under the card: «← знаю» on the left and
/// «не знаю →» on the right, each in the color of its meaning.
class SwipeHints extends StatelessWidget {
  const new({
    required this.leftLabel,
    required this.rightLabel,
    this.mode = SwipeHintsMode.normal,
    this.inverted = false,
    super.key,
  });

  /// Meaning of the left swipe, for example «знаю».
  final String leftLabel;

  /// Meaning of the right swipe, for example «не знаю».
  final String rightLabel;

  final SwipeHintsMode mode;

  /// Swipe meanings are swapped in the settings: «знаю» is on the right.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: _Hint(text: '← $leftLabel', know: !inverted, mode: mode),
        ),
        Flexible(
          child: _Hint(text: '$rightLabel →', know: inverted, mode: mode),
        ),
      ],
    );
  }
}

/// How [SwipeHints] look.
enum SwipeHintsMode {
  /// Both meanings in their colors.
  normal,

  /// Dimmed: swipes do nothing while the answer field is open.
  muted,

  /// The «не знаю» meaning (right unless inverted) in a pill: the hint
  /// «показать ещё» after a wrong answer.
  accentDontKnow,
}

class _Hint extends StatelessWidget {
  const new({required this.text, required this.know, required this.mode});

  static const _padding = EdgeInsets.symmetric(horizontal: 12, vertical: 6);

  final String text;

  /// The hint stands for «знаю» rather than «не знаю».
  final bool know;

  final SwipeHintsMode mode;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelLarge?.copyWith(
        color: _color(palette, theme.colorScheme),
      ),
    );
    if (know || mode != SwipeHintsMode.accentDontKnow) {
      return Padding(padding: _padding, child: label);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.dontKnowContainer,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(padding: _padding, child: label),
    );
  }

  Color _color(AppPalette palette, ColorScheme scheme) {
    if (mode == SwipeHintsMode.muted) {
      return scheme.onSurfaceVariant.withValues(alpha: 0.5);
    }

    return know ? palette.know : palette.dontKnow;
  }
}
