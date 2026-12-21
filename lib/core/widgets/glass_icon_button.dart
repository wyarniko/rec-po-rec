import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';

/// A round button of glass: «✕», «Назад», «Отменить» in the bars that float
/// over a screen (ADR 0005).
///
/// [blur] as in [GlassSurface]: off where only the backdrop is behind.
class GlassIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.blur = true,
    super.key,
  });

  /// Diameter of the button: the size of a touch target.
  static const double size = 48;

  final IconData icon;

  final String tooltip;

  /// `null` makes the button inactive.
  final VoidCallback? onPressed;

  final bool blur;

  @override
  Widget build(BuildContext context) {
    final press = onPressed;
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: press != null,
        label: tooltip,
        onTap: press,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: size,
          child: GlassSurface(
            blur: blur,
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: press,
                child: Icon(
                  icon,
                  color: press == null
                      ? scheme.onSurface.withValues(alpha: 0.38)
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
