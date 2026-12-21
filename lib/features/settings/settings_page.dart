import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/scroll_edge_fade.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';

/// A page of settings opened from the «Настройки» tab. Every change on it
/// is saved at once, so it has only «Назад».
class SettingsPage extends StatelessWidget {
  const new({required this.title, required this.children, super.key});

  final String title;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const ScreenBackButton(), title: Text(title)),
      body: ScrollEdgeFade(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: children,
        ),
      ),
    );
  }
}
