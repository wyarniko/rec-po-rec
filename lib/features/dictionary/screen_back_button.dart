import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';

/// «Назад» or «Закрыть» of a screen's top bar: a round glass button with a
/// Russian tooltip. The bar is clear, so only the backdrop is behind it.
class ScreenBackButton extends StatelessWidget {
  const new({this.icon = Icons.arrow_back, this.tooltip = 'Назад', super.key});

  /// «✕» that leaves a screen without saving.
  const new close({this.tooltip = 'Закрыть', super.key}) : icon = Icons.close;

  final IconData icon;

  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassIconButton(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: icon,
        tooltip: tooltip,
        blur: false,
      ),
    );
  }
}
