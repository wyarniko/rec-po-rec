import 'package:rec_po_rec/domain/model/app_settings.dart';

/// User settings, kept in the user's database.
abstract interface class SettingsRepository {
  /// Stored settings, or defaults on first launch.
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
