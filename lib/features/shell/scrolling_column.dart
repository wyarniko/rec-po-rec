import 'package:flutter/material.dart';

/// Blocks of a tab screen one under another, scrolled together; the
/// blocks stretch to the screen width.
class ScrollingColumn extends StatelessWidget {
  const new({
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
    this.spacing = 16,
    super.key,
  });

  final List<Widget> children;

  final EdgeInsetsGeometry padding;

  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
