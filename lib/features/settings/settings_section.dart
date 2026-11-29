import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// A group of settings: an upper-case title over a white block of tiles
/// separated by hairlines.
class SettingsSection extends StatelessWidget {
  const new({required this.title, required this.children, super.key});

  final String title;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(header: true, child: CaptionText(title)),
          ),
          Panel(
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
        ],
      ),
    );
  }
}
