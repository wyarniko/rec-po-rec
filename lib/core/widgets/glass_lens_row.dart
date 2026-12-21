import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Equal segments in a row with a lens under the selected one: the lens
/// flows to a new segment with a slight overshoot, like a drop of liquid
/// (ADR 0005). Used inside glass: the tab bar, the session tabs.
///
/// With «Убрать анимацию» on, the lens jumps.
class GlassLensRow extends StatelessWidget {
  const new({
    required this.selected,
    required this.children,
    this.inset = 4,
    super.key,
  });

  /// Time the lens takes to flow to another segment.
  static const duration = Duration(milliseconds: 420);

  /// A spring with a slight overshoot.
  static const curve = Cubic(0.3, 1.32, 0.55, 1);

  /// Index of the segment under the lens.
  final int selected;

  final List<Widget> children;

  /// Gap between the lens and the edge of the glass.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final count = children.length;
    final still = MediaQuery.disableAnimationsOf(context);
    final x = count == 1 ? 0.0 : -1 + 2 * selected / (count - 1);

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedAlign(
            alignment: AlignmentDirectional(
              x,
              0,
            ).resolve(Directionality.of(context)),
            duration: still ? Duration.zero : duration,
            curve: curve,
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Padding(
                padding: EdgeInsets.all(inset),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: GlassStyle.of(context).lens,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(children: [for (final child in children) Expanded(child: child)]),
      ],
    );
  }
}
