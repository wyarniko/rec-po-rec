import 'package:flutter/material.dart';

/// «Назад» or «Закрыть» of a screen's top bar, with a Russian tooltip.
class ScreenBackButton extends StatelessWidget {
  const new({this.icon = Icons.arrow_back, this.tooltip = 'Назад', super.key});

  /// «✕» that leaves a screen without saving.
  const new close({this.tooltip = 'Закрыть', super.key}) : icon = Icons.close;

  final IconData icon;

  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: Icon(icon),
      tooltip: tooltip,
    );
  }
}
