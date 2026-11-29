import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/speech_queue.dart';

void main() {
  late SpeechQueue queue;
  late List<String> done;

  setUp(() {
    queue = SpeechQueue();
    done = [];
  });

  Future<void> Function() task(String name, [Completer<void>? gate]) =>
      () async {
        await gate?.future;
        done.add(name);
      };

  test('runs tasks one at a time, urgent ones before later ones', () async {
    final gate = Completer<void>();
    final first = queue.run(task('first', gate));
    final later = queue.runLater(task('later'));
    final urgent = queue.run(task('urgent'));

    gate.complete();
    await Future.wait([first, later, urgent]);

    expect(done, ['first', 'urgent', 'later']);
  });

  test('a hold keeps later tasks back until released', () async {
    queue.hold();
    final later = queue.runLater(task('later'));
    await pumpEventQueue();
    expect(done, isEmpty);

    final urgent = queue.run(task('urgent'));
    queue.release();
    await Future.wait([later, urgent]);

    expect(done, ['urgent', 'later']);
  });

  test('gives back what a task returns or throws', () async {
    expect(await queue.run(() async => 7), 7);
    await expectLater(
      queue.runLater<void>(() async => throw StateError('failed')),
      throwsStateError,
    );
    expect(await queue.run(() async => 'next'), 'next');
  });
}
