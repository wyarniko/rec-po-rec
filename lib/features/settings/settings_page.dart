import 'dart:async';

import 'package:flutter/material.dart';

/// Opens a [SettingsPage] with [body] under [title].
Future<void> openSettingsPage(
  BuildContext context, {
  required String title,
  required Widget body,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => SettingsPage(title: title, body: body),
  ),
);

/// A page of the second level of the settings: «Занятие», «Карточка»,
/// «Голос», «Данные», «О приложении».
class SettingsPage extends StatelessWidget {
  const new({required this.title, required this.body, super.key});

  final String title;

  /// The group of settings.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [body],
      ),
    );
  }
}
