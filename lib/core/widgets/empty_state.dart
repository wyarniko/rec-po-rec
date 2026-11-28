import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Placeholder of an empty screen: an illustration of simple shapes, a
/// title, a message and up to two buttons.
///
/// A button is shown when its label is given; without a callback it is
/// disabled.
class EmptyState extends StatelessWidget {
  const new({
    required this.title,
    this.message,
    this.icon = Icons.auto_stories_outlined,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    super.key,
  });

  final String title;

  final String? message;

  /// Icon in the middle of the illustration.
  final IconData icon;

  /// Label of the main, filled button.
  final String? actionLabel;

  final VoidCallback? onAction;

  /// Label of the second, text button.
  final String? secondaryActionLabel;

  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Illustration(icon: icon),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (message case final text?) _Message(text),
            _Actions(owner: this),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.owner});

  final EmptyState owner;

  @override
  Widget build(BuildContext context) {
    final primary = owner.actionLabel;
    final secondary = owner.secondaryActionLabel;
    if (primary == null && secondary == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (primary != null)
            FilledButton(onPressed: owner.onAction, child: Text(primary)),
          if (secondary != null)
            TextButton(
              onPressed: owner.onSecondaryAction,
              child: Text(secondary),
            ),
        ],
      ),
    );
  }
}

/// A large circle with the icon and two small circles around it.
class _Illustration extends StatelessWidget {
  const new({required this.icon});

  static const double _size = 120;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _Circle(diameter: 104, color: scheme.primaryContainer),
            Positioned(
              top: 2,
              right: 4,
              child: _Circle(diameter: 26, color: palette.knowContainer),
            ),
            Positioned(
              bottom: 8,
              left: 2,
              child: _Circle(diameter: 16, color: palette.dontKnowContainer),
            ),
            Icon(icon, size: 48, color: scheme.onPrimaryContainer),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const new({required this.diameter, required this.color});

  final double diameter;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
