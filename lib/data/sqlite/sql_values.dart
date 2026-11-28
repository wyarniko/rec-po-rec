/// Conversions between Dart values and SQLite columns.
///
/// Times and durations are stored as whole microseconds, so a value read
/// back equals the one written (undo compares log times exactly). Times are
/// read back in local time, like `DateTime.now()`. Enums are stored by name.
abstract final class SqlValues {
  static int? time(DateTime? value) => value?.microsecondsSinceEpoch;

  static DateTime? readTime(Object? value) =>
      value == null ? null : DateTime.fromMicrosecondsSinceEpoch(value as int);

  static int? duration(Duration? value) => value?.inMicroseconds;

  static Duration? readDuration(Object? value) =>
      value == null ? null : Duration(microseconds: value as int);

  static int flag({required bool value}) => value ? 1 : 0;

  static bool readFlag(Object? value) => value == 1;

  /// The enum value called [name]; `null` for `null` or an unknown name.
  static T? readEnum<T extends Enum>(List<T> values, Object? name) =>
      name == null ? null : values.asNameMap()[name as String];
}
