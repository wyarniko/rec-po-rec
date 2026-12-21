import 'package:flutter/material.dart';

/// Speaks a word or an example. Hidden when [onPressed] is `null`: there is
/// no Serbian voice on the device.
///
/// While the sound is [preparing], a small spinner stands in for the icon
/// and screen readers hear [preparingLabel]; a tap then is up to
/// [onPressed], which cancels.
class SpeakButton extends StatelessWidget {
  const new({
    required this.onPressed,
    this.preparing = false,
    this.tooltip = 'Озвучить',
    this.color,
    super.key,
  });

  /// Label while the sound is being prepared.
  static const preparingLabel = 'Готовим озвучку…';

  final VoidCallback? onPressed;

  /// The sound is being synthesized and does not play yet.
  final bool preparing;

  /// Label for screen readers and the long-press tooltip.
  final String tooltip;

  /// Color of the icon; the accent when `null`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final speak = onPressed;
    if (speak == null) return const SizedBox.shrink();

    return IconButton(
      onPressed: speak,
      icon: preparing ? const _Spinner() : const Icon(Icons.volume_up),
      tooltip: preparing ? preparingLabel : tooltip,
      color: color ?? Theme.of(context).colorScheme.primary,
    );
  }
}

/// A spinner the size of the icon, in the icon's colour.
class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 24,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
