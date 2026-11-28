import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/repository/settings_repository.dart';

/// [SettingsRepository] in memory, for tests; starts from the given settings.
class MemorySettingsRepository implements SettingsRepository {
  new([AppSettings initial = const AppSettings()]) : _settings = initial;

  AppSettings _settings;

  @override
  Future<AppSettings> load() => Future.value(_settings);

  @override
  Future<void> save(AppSettings settings) {
    _settings = settings;

    return Future.value();
  }
}
