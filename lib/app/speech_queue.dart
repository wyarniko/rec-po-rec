import 'dart:async';
import 'dart:collection';

/// Work for the speech engine, one task at a time: what is to be spoken
/// goes first, synthesis ahead of time only once nothing waits to be
/// spoken.
class SpeechQueue {
  final _urgent = Queue<_Task>();

  final _later = Queue<_Task>();

  var _busy = false;

  var _holds = 0;

  /// Runs [task] after the urgent tasks before it.
  Future<T> run<T>(Future<T> Function() task) => _add(_urgent, task);

  /// Runs [task] once no urgent task waits and nothing holds the queue.
  Future<T> runLater<T>(Future<T> Function() task) => _add(_later, task);

  /// Keeps tasks of [runLater] from starting until [release]: a request to
  /// speak is about to put an urgent task.
  void hold() {
    _holds += 1;
  }

  void release() {
    _holds -= 1;
    _next();
  }

  Future<T> _add<T>(Queue<_Task> lane, Future<T> Function() task) {
    final done = Completer<T>();
    lane.add(() => _complete(done, task));
    _next();

    return done.future;
  }

  void _next() {
    if (_busy) return;
    final lane = _urgent.isNotEmpty || _holds > 0 ? _urgent : _later;
    if (lane.isEmpty) return;
    _busy = true;
    unawaited(lane.removeFirst()().whenComplete(_done));
  }

  void _done() {
    _busy = false;
    _next();
  }

  static Future<void> _complete<T>(
    Completer<T> done,
    Future<T> Function() task,
  ) async {
    try {
      done.complete(await task());
    } on Object catch (error, stack) {
      done.completeError(error, stack);
    }
  }
}

typedef _Task = Future<void> Function();
