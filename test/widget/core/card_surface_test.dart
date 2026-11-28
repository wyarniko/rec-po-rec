import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';

import 'pump_themed.dart';

void main() {
  group('CardSurface', () {
    testWidgets('is a white card with rounded corners', (tester) async {
      await pumpThemed(tester, const CardSurface(child: Text('voda')));

      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('voda'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, AppTheme.light.colorScheme.surfaceContainerLowest);
      expect(material.borderRadius, CardSurface.borderRadius);
    });
  });
}
