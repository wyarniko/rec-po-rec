import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// A group of settings: a white block of tiles separated by hairlines.
class SettingsSection extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Panel(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0) const Divider(),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
