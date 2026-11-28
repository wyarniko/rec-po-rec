import 'package:flutter/material.dart';

/// Speaks a word or an example. Hidden when [onPressed] is `null`: there is
/// no Serbian voice on the device.
class SpeakButton extends StatelessWidget {
  const new({required this.onPressed, this.tooltip = 'Озвучить', super.key});

  final VoidCallback? onPressed;

  /// Label for screen readers and the long-press tooltip.
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final speak = onPressed;
    if (speak == null) return const SizedBox.shrink();

    return IconButton(
      onPressed: speak,
      icon: const Icon(Icons.volume_up),
      tooltip: tooltip,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}
