import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Outlined text field of the design: white, radius 12, a hairline border
/// that turns plum and thicker on focus.
abstract final class FieldDecoration {
  static const _radius = BorderRadius.all(Radius.circular(12));

  static InputDecoration of(
    BuildContext context, {
    required String label,
    String? hint,
    Widget? suffixIcon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final outline = AppPalette.of(context).outline;

    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: _border(outline),
      enabledBorder: _border(outline),
      focusedBorder: _border(scheme.primary, width: 2),
      errorBorder: _border(scheme.error),
      focusedErrorBorder: _border(scheme.error, width: 2),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: _radius,
        borderSide: BorderSide(color: color, width: width),
      );
}
