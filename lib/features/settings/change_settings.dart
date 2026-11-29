import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

/// Saves the settings changed by [change]; the screen updates at once and
/// storage follows.
void changeSettings(
  BuildContext context,
  AppSettings Function(AppSettings current) change,
) {
  final store = AppStoreScope.read(context);
  unawaited(store.updateSettings(change(store.settings)));
}
