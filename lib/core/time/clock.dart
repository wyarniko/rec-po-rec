/// Source of the current time; tests pass a fixed one.
abstract interface class Clock {
  DateTime now();
}

/// The device clock, in local time.
class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}
