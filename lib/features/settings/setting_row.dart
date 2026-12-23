import 'package:flutter/material.dart';

/// A one-line row of the first level of the settings: the name, the current
/// value on the right, and what a tap opens.
class SettingRow extends StatelessWidget {
  const new({required this.title, required this.onTap, this.value, super.key});

  final String title;

  final String? value;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = value;

    return ListTile(
      minTileHeight: 60,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        children: [
          Flexible(child: Text(title)),
          if (shown != null)
            Flexible(
              child: Text(
                shown,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
