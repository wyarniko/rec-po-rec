import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rec_po_rec/app/photo_storage.dart';
import 'package:rec_po_rec/core/time/clock.dart';

class _FixedClock implements Clock {
  const new(this.time);

  final DateTime time;

  @override
  DateTime now() => time;
}

final _t0 = DateTime.fromMicrosecondsSinceEpoch(1764324000000000);

void main() {
  late Directory root;
  late PhotoStorage storage;

  setUp(() {
    root = Directory.systemTemp.createTempSync('photo_storage');
    storage = PhotoStorage(
      directory: () async => root,
      clock: _FixedClock(_t0),
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<String> save(String wordId, {String name = 'IMG_1.JPG'}) =>
      storage.save(wordId, name: name, bytes: Stream.value([1, 2, 3]));

  group('PhotoStorage', () {
    test('tells own photos from shipped assets', () {
      expect(PhotoStorage.isOwn('/data/photos/voda.jpg'), isTrue);
      expect(PhotoStorage.isOwn('assets/images/words/voda.jpg'), isFalse);
      expect(PhotoStorage.isOwn(null), isFalse);
    });

    test('copies a photo to photos/<id>-<timestamp>.<ext>', () async {
      final path = await save('voda');

      expect(
        path,
        p.join(root.path, 'photos', 'voda-${_t0.microsecondsSinceEpoch}.jpg'),
      );
      expect(File(path).readAsBytesSync(), [1, 2, 3]);
      expect(PhotoStorage.isOwn(path), isTrue);
    });

    test('keeps only safe characters of the id in the name', () async {
      final path = await save('custom/1 a', name: 'photo');

      expect(p.basename(path), 'custom_1_a-${_t0.microsecondsSinceEpoch}');
    });

    test('deletes an own photo', () async {
      final path = await save('voda');

      await storage.delete(path);

      expect(File(path).existsSync(), isFalse);
    });

    test('leaves assets, other files and missing photos alone', () async {
      final other = File(p.join(root.path, 'other.jpg'))..writeAsBytesSync([1]);

      await storage.delete('assets/images/words/voda.jpg');
      await storage.delete(other.path);
      await storage.delete(p.join(root.path, 'photos', 'missing.jpg'));
      await storage.delete(null);

      expect(other.existsSync(), isTrue);
    });
  });
}
