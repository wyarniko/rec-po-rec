import 'package:rec_po_rec/data/sqlite/user_schema.dart';
import 'package:sqflite/sqflite.dart';

/// The user database `user.db`: progress, the answer log, settings, own
/// words and categories, edits, hidden words and error reports. Survives
/// dictionary updates; see [UserSchema] for the tables.
abstract final class UserDatabase {
  static const fileName = 'user.db';

  /// Opens the database at [path], creating it or running the missing
  /// [migrations] (by default [UserSchema.migrations]) in one transaction.
  static Future<Database> open(
    DatabaseFactory factory,
    String path, {
    List<List<String>> migrations = UserSchema.migrations,
  }) => factory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: migrations.length,
      onCreate: (database, version) => _migrate(database, migrations, 0),
      onUpgrade: (database, from, _) => _migrate(database, migrations, from),
    ),
  );

  static Future<void> _migrate(
    Database database,
    List<List<String>> migrations,
    int from,
  ) async {
    final batch = database.batch();
    migrations.skip(from).expand((step) => step).forEach(batch.execute);
    await batch.commit(noResult: true);
  }
}
