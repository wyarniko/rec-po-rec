import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/domain/repository/dictionary_repository.dart';
import 'package:rec_po_rec/domain/repository/progress_repository.dart';
import 'package:rec_po_rec/domain/repository/settings_repository.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';

/// Everything the app talks to outside its own widgets. Built once in
/// `main.dart`; tests build it from in-memory repositories.
class AppServices {
  const new({
    required this.dictionary,
    required this.progress,
    required this.settings,
    required this.userContent,
    this.clock = const SystemClock(),
  });

  final DictionaryRepository dictionary;
  final ProgressRepository progress;
  final SettingsRepository settings;
  final UserContentRepository userContent;
  final Clock clock;
}

/// Makes [AppServices] available to the widget tree.
class AppScope extends InheritedWidget {
  const new({required this.services, required super.child, super.key});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above $context');

    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
