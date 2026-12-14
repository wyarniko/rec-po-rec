import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/glass_sheen.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

/// The two grade buttons under a [SwipeCard]: one on each side of the
/// swipe, in the color of its meaning — «знаю» on the left, «не знаю» on
/// the right unless [inverted]. A press grades the card the way a swipe to
/// that side does; the swipe is a shortcut, not the only way (WCAG 2.5.1).
///
/// [caption] under the buttons says what to do now: «или смахните
/// карточку», why the buttons are inactive, which grade is advised.
///
/// The buttons live outside the card: a drag never rebuilds them.
class GradeButtons extends StatelessWidget {
  const new({
    required this.leftLabel,
    required this.rightLabel,
    required this.onPressed,
    this.inverted = false,
    this.mode = GradeButtonsMode.normal,
    this.caption,
    super.key,
  });

  /// Height of a button.
  static const double height = 56;

  /// Meaning of the left button and swipe, for example «Уже знаю».
  final String leftLabel;

  /// Meaning of the right button and swipe, for example «Начать учить».
  final String rightLabel;

  /// Called with the side of the pressed button. `null` makes both
  /// inactive: the card is not answered yet.
  final ValueChanged<SwipeSide>? onPressed;

  /// «Знаю» is on the right.
  final bool inverted;

  final GradeButtonsMode mode;

  final String? caption;

  @override
  Widget build(BuildContext context) {
    final text = caption;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          spacing: 12,
          children: [
            for (final side in SwipeSide.values)
              Expanded(child: _buttonOf(side)),
          ],
        ),
        if (text != null) _Caption(text),
      ],
    );
  }

  Widget _buttonOf(SwipeSide side) {
    final look = _lookOf(know: (side == SwipeSide.left) != inverted);
    final press = onPressed;

    return _GradeButton(
      label: side == SwipeSide.left ? leftLabel : rightLabel,
      side: side,
      look: look,
      onPressed: press == null || look == _Look.locked
          ? null
          : () => press(side),
    );
  }

  _Look _lookOf({required bool know}) {
    if (know) {
      return mode == GradeButtonsMode.lockKnow ? _Look.locked : _Look.know;
    }

    return mode == GradeButtonsMode.adviseDontKnow
        ? _Look.advised
        : _Look.dontKnow;
  }
}

/// What the grade buttons stress.
enum GradeButtonsMode {
  /// Both in their colors.
  normal,

  /// «Не знаю» framed: the answer was wrong, the person still decides.
  adviseDontKnow,

  /// «Знаю» locked: a false friend is not dismissed before it is revealed.
  lockKnow,
}

enum _Look { know, dontKnow, advised, locked }

class _GradeButton extends StatelessWidget {
  const new({
    required this.label,
    required this.side,
    required this.look,
    required this.onPressed,
  });

  /// Opacity of an inactive button, as in Material.
  static const double _inactive = 0.38;

  final String label;

  final SwipeSide side;

  final _Look look;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = _colors(context);
    final locked = look == _Look.locked;
    // A locked button keeps its look: the lock says why it is inactive.
    final fade = locked ? 1.0 : _inactive;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(alpha: fade),
        disabledForegroundColor: foreground.withValues(alpha: fade),
        minimumSize: const Size.fromHeight(GradeButtons.height),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const StadiumBorder(),
        side: _border(context, foreground),
        // Tinted glass: the meaning's color under a sheen (ADR 0005).
        backgroundBuilder: GlassSheen.build,
        textStyle: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: _Content(label: label, side: side, locked: locked),
    );
  }

  (Color, Color) _colors(BuildContext context) {
    final palette = AppPalette.of(context);
    final scheme = Theme.of(context).colorScheme;

    return switch (look) {
      _Look.know => (palette.know, palette.knowContainer),
      _Look.dontKnow ||
      _Look.advised => (palette.dontKnowOnContainer, palette.dontKnowContainer),
      _Look.locked => (scheme.onSurfaceVariant, scheme.surfaceContainerLowest),
    };
  }

  BorderSide? _border(BuildContext context, Color foreground) => switch (look) {
    _Look.advised => BorderSide(color: foreground, width: 2),
    _Look.locked => BorderSide(color: AppPalette.of(context).outline, width: 2),
    _ => null,
  };
}

/// The label with the arrow of its side, or the lock.
class _Content extends StatelessWidget {
  const new({required this.label, required this.side, required this.locked});

  final String label;

  final SwipeSide side;

  final bool locked;

  @override
  Widget build(BuildContext context) {
    final leading = locked || side == SwipeSide.left;
    final icon = Icon(_icon, size: 20);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        if (leading) icon,
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        if (!leading) icon,
      ],
    );
  }

  IconData get _icon {
    if (locked) return Icons.lock_outline;

    return side == SwipeSide.left ? Icons.arrow_back : Icons.arrow_forward;
  }
}

class _Caption extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 13,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
