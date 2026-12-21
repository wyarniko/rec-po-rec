import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';

import 'pump_themed.dart';

Finder get _blur => find.byType(BackdropFilter);

/// Shows [child] with «Повышенная контрастность» on.
Future<void> _pumpHighContrast(WidgetTester tester, Widget child) => pumpThemed(
  tester,
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(highContrast: true),
      child: child,
    ),
  ),
);

void main() {
  group('GlassSurface', () {
    testWidgets('blurs what is behind it', (tester) async {
      await pumpThemed(tester, const GlassSurface(child: Text('Учить')));

      expect(find.text('Учить'), findsOneWidget);
      expect(_blur, findsOneWidget);
    });

    testWidgets('over the still backdrop it does without the blur', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const GlassSurface(blur: false, child: Text('Учить')),
      );

      expect(find.text('Учить'), findsOneWidget);
      expect(_blur, findsNothing);
    });

    testWidgets('with high contrast it is solid, without the blur', (
      tester,
    ) async {
      await _pumpHighContrast(tester, const GlassSurface(child: Text('Учить')));

      expect(find.text('Учить'), findsOneWidget);
      expect(_blur, findsNothing);
    });
  });

  group('GlassIconButton', () {
    testWidgets('is a named button of touch-target size', (tester) async {
      var presses = 0;
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        GlassIconButton(
          icon: Icons.close,
          tooltip: 'Закончить занятие',
          onPressed: () => presses += 1,
        ),
      );

      expect(
        tester.getSize(find.byType(GlassIconButton)),
        const Size.square(GlassIconButton.size),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Закончить занятие')),
        isSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
          label: 'Закончить занятие',
        ),
      );
      await tester.tap(find.byType(GlassIconButton));
      expect(presses, 1);
      semantics.dispose();
    });

    testWidgets('without an action it is inactive', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const GlassIconButton(
          icon: Icons.undo,
          tooltip: 'Отменить последнюю оценку',
          onPressed: null,
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Отменить последнюю оценку')),
        isSemantics(
          isButton: true,
          isEnabled: false,
          hasEnabledState: true,
          label: 'Отменить последнюю оценку',
        ),
      );
      semantics.dispose();
    });
  });
}
