import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Root widget of the app.
class RecPoRecApp extends StatelessWidget {
  const new({super.key});

  /// Name shown in the task switcher and on the placeholder screen.
  static const title = 'Reč po reč';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: title,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const Scaffold(body: Center(child: Text(title))),
    );
  }
}
