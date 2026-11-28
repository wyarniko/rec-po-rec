import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';

import 'pump_themed.dart';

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
      expect(image.image, const AssetImage('assets/images/voda.jpg'));
      expect(image.fit, BoxFit.cover);
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        const BorderRadius.all(Radius.circular(20)),
      );
    });

    testWidgets('shows a user photo from a file', (tester) async {
      await pumpThemed(tester, const WordImage(path: '/photos/voda.jpg'));

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<FileImage>());
    });
  });
}
