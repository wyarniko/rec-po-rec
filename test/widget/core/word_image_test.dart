import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';

import 'pump_themed.dart';

/// A valid PNG of one pixel.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

ImageProvider<Object> _shown(WidgetTester tester) =>
    tester.widget<Image>(find.byType(Image)).image;

/// Opacity of the photo while it appears.
double _opacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(WordImage),
        matching: find.byType(AnimatedOpacity),
      ),
    )
    .opacity;

/// Shows the photo at [path] and lets the file load and decode; returns
/// the opacity of the photo before it was ready.
Future<double?> _pumpLoaded(WidgetTester tester, String path) async {
  final before = await tester.runAsync(() async {
    await pumpThemed(tester, WordImage(path: path));
    final opacity = find.byType(AnimatedOpacity).evaluate().isEmpty
        ? null
        : _opacity(tester);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    return opacity;
  });
  await tester.pumpAndSettle();

  return before;
}

void main() {
  group('WordImage', () {
    testWidgets('draws nothing without a path', (tester) async {
      await pumpThemed(
        tester,
        const Column(
          children: [
            WordImage(path: null),
            WordImage(path: ''),
          ],
        ),
      );

      expect(find.byType(Image), findsNothing);
    });

    testWidgets('shows an asset photo cropped to rounded corners', (
      tester,
    ) async {
      await pumpThemed(tester, const WordImage(path: 'assets/images/voda.jpg'));

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as ResizeImage).imageProvider,
        const AssetImage('assets/images/voda.jpg'),
      );
      expect(image.fit, BoxFit.cover);
      expect(image.height, 180);
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        const BorderRadius.all(Radius.circular(20)),
      );
    });

    testWidgets('shows a user photo from a file', (tester) async {
      await pumpThemed(tester, const WordImage(path: '/photos/voda.jpg'));

      final provider = _shown(tester) as ResizeImage;
      expect(provider.imageProvider, isA<FileImage>());
      expect(
        (provider.imageProvider as FileImage).file.path,
        '/photos/voda.jpg',
      );
    });

    testWidgets('decodes the photo at the width it is laid out at', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpThemed(
        tester,
        const WordImage(path: 'assets/images/voda.jpg', height: 200),
      );

      // 360 logical pixels less the padding of 20 on both sides.
      expect(tester.getSize(find.byType(WordImage)), const Size(320, 200));
      expect((_shown(tester) as ResizeImage).width, 960);
      expect((_shown(tester) as ResizeImage).height, isNull);
    });

    testWidgets('fades a photo in once it is decoded', (tester) async {
      final folder = Directory.systemTemp.createTempSync('word_image');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/photo.png')..writeAsBytesSync(_png);

      final before = await _pumpLoaded(tester, file.path);

      expect(before, 0);
      expect(_opacity(tester), 1);
      expect(find.byType(RawImage), findsOneWidget);
    });

    testWidgets('draws nothing when the photo cannot be read', (tester) async {
      final folder = Directory.systemTemp.createTempSync('word_image');
      addTearDown(() => folder.deleteSync(recursive: true));

      await _pumpLoaded(tester, '${folder.path}/missing.jpg');

      expect(find.byType(RawImage), findsNothing);
      expect(tester.getSize(find.byType(WordImage)), Size.zero);
    });
  });
}
