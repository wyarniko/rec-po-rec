import 'package:flutter/services.dart';

/// The dictionary shipped inside the app.
abstract final class DictionaryAsset {
  static const path = 'assets/dictionary/dictionary.json';

  /// Raw JSON of the shipped dictionary. Not cached: it is read once per
  /// launch, and decoded only when the dictionary database is rebuilt.
  static Future<String> load([AssetBundle? bundle]) =>
      (bundle ?? rootBundle).loadString(path, cache: false);
}
