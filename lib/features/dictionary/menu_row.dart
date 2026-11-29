import 'package:flutter/material.dart';

/// An icon and a label: the content of a popup menu item.
class MenuRow extends StatelessWidget {
  const new({required this.icon, required this.label, super.key});

  final IconData icon;

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Icon(icon),
        Flexible(child: Text(label)),
      ],
    );
  }
}
