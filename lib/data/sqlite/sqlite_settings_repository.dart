import 'dart:convert';

import 'package:rec_po_rec/data/sqlite/app_settings_codec.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/repository/settings_repository.dart';
import 'package:sqflite/sqflite.dart';

/// [SettingsRepository] over the `settings (key, value)` table of the user
/// database: one row per setting, the value as JSON (see
/// [AppSettingsCodec]).
class SqliteSettingsRepository implements SettingsRepository {
  const new(this._database);

  final Database _database;

  @override
  Future<AppSettings> load() async {
    final rows = await _database.query('settings');

    return AppSettingsCodec.fromJson({
      for (final row in rows)
        row['key']! as String: _decode(row['value']! as String),
    });
  }

  @override
  Future<void> save(AppSettings settings) => _database.transaction((txn) async {
    final batch = txn.batch();
    batch.delete('settings');
    for (final MapEntry(:key, :value) in AppSettingsCodec.toJson(
      settings,
    ).entries) {
      batch.insert('settings', {'key': key, 'value': jsonEncode(value)});
    }
    await batch.commit(noResult: true);
  });

  /// A damaged value reads as missing, so the setting takes its default.
  static Object? _decode(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }
}
