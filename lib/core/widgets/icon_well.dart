import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// An icon in a plum-tinted squircle at the start of a row: the rows of the
/// home screen and of the «Добавить» sheet.
class IconWell extends StatelessWidget {
  const new(this.icon, {super.key});

  /// Side of the squircle.
  static const double size = 40;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: GlassStyle.of(context).lens,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        child: Icon(
          icon,
          size: 22,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
