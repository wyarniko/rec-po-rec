import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/shell/app_shell.dart';

/// Root widget of the app.
class RecPoRecApp extends StatelessWidget {
  const new({required this.store, required this.speech, super.key});

  /// Name shown in the task switcher and on the home screen.
  static const title = 'Reč po reč';

  final AppStore store;

  final SpeechService speech;

  @override
  Widget build(BuildContext context) {
    return AppStoreScope(
      store: store,
      child: SpeechScope(
        speech: speech,
        child: MaterialApp(
          title: title,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          debugShowCheckedModeBanner: false,
          // Glass on one screen shares one read of the backdrop.
          builder: (context, child) =>
              BackdropGroup(child: child ?? const SizedBox.shrink()),
          // The interface is Russian only (docs/product/overview.md).
          locale: const Locale('ru'),
          supportedLocales: const [Locale('ru')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const AppShell(),
        ),
      ),
    );
  }
}
