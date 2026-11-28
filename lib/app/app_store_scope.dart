import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/speech_service.dart';

/// Makes the [AppStore] available to screens and rebuilds them when it
/// changes.
class AppStoreScope extends InheritedNotifier<AppStore> {
  const new({required AppStore store, required super.child, super.key})
    : super(notifier: store);

  /// The store; the calling widget rebuilds when it changes.
  static AppStore of(BuildContext context) => _scope(
    context.dependOnInheritedWidgetOfExactType<AppStoreScope>(),
    context,
  );

  /// The store without subscribing to changes, for callbacks.
  static AppStore read(BuildContext context) =>
      _scope(context.getInheritedWidgetOfExactType<AppStoreScope>(), context);

  static AppStore _scope(AppStoreScope? scope, BuildContext context) {
    assert(scope != null, 'AppStoreScope is missing above $context');

    return scope!.notifier!;
  }
}

/// Makes the [SpeechService] available; rebuilds when voices are found.
class SpeechScope extends InheritedNotifier<SpeechService> {
  const new({required SpeechService speech, required super.child, super.key})
    : super(notifier: speech);

  static SpeechService of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SpeechScope>();

    return scope?.notifier ?? _silent;
  }

  static final SpeechService _silent = SilentSpeechService();
}
