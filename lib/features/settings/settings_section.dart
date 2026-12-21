import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// A group of settings: an optional upper-case title over a panel of tiles
/// separated by hairlines.
class SettingsSection extends StatelessWidget {
  const new({required this.children, this.title, super.key});

  final String? title;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final caption = title;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (caption != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(header: true, child: CaptionText(caption)),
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
