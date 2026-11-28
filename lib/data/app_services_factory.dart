import 'package:path/path.dart' show join;
import 'package:rec_po_rec/app/app_services.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_asset.dart';
import 'package:rec_po_rec/data/sqlite/dictionary_database.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_dictionary_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_progress_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_settings_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_user_content_repository.dart';
import 'package:rec_po_rec/data/sqlite/user_database.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

/// Opens `dictionary.db` and `user.db` and builds [AppServices] over them.
///
/// The dictionary database is rebuilt from the shipped dictionary when its
/// version changed; the user database is created or migrated. Needs
/// `WidgetsFlutterBinding.ensureInitialized()` for the default asset and
/// database location. Tests pass [databaseFactory] (for example
/// `databaseFactoryFfi`), a [directory] and the dictionary JSON.
Future<AppServices> openAppServices({
  sqflite.DatabaseFactory? databaseFactory,
  String? directory,
  Future<String> Function() loadDictionaryJson = DictionaryAsset.load,
  Clock clock = const SystemClock(),
}) async {
  final factory = databaseFactory ?? sqflite.databaseFactory;
  final folder = directory ?? await factory.getDatabasesPath();
  final (dictionary, user) = await (
    DictionaryDatabase.open(
      factory,
      join(folder, DictionaryDatabase.fileName),
      loadJson: loadDictionaryJson,
    ),
    UserDatabase.open(factory, join(folder, UserDatabase.fileName)),
  ).wait;

  return AppServices(
    dictionary: SqliteDictionaryRepository(dictionary),
    progress: SqliteProgressRepository(user),
    settings: SqliteSettingsRepository(user),
    userContent: SqliteUserContentRepository(user),
    clock: clock,
  );
}
