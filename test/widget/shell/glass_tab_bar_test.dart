import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/shell/glass_tab_bar.dart';

const _tabs = [
  GlassTab(
    label: 'Учить',
    icon: Icons.school_outlined,
    selectedIcon: Icons.school,
  ),
  GlassTab(
    label: 'Словарь',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book,
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  required int selected,
  ValueChanged<int>? onSelected,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      extendBody: true,
      body: const SizedBox.expand(),
      bottomNavigationBar: GlassTabBar(
        tabs: _tabs,
        selectedIndex: selected,
        onSelected: onSelected ?? (_) {},
      ),
    ),
  ),
);

void main() {
  group('GlassTabBar', () {
    testWidgets('floats clear of the screen edges', (tester) async {
      await _pump(tester, selected: 0);

      final bar = tester.getRect(find.byType(GlassTabBar));
      final glass = tester.getRect(
        find
            .descendant(
              of: find.byType(GlassTabBar),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(glass.height, GlassTabBar.height);
      expect(glass.left - bar.left, GlassTabBar.margin);
      expect(bar.bottom - glass.bottom, greaterThan(0));
    });

    testWidgets('a tap selects the tab', (tester) async {
      final taps = <int>[];
      await _pump(tester, selected: 0, onSelected: taps.add);

      await tester.tap(find.text('Словарь'));

      expect(taps, [1]);
    });

    testWidgets('screen readers hear the tabs and which one is selected', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, selected: 1);

      expect(
        tester.getSemantics(find.text('Словарь')),
        isSemantics(
          isSelected: true,
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
          label: 'Словарь',
          hint: 'Вкладка 2 из 2',
        ),
      );
      expect(
        tester.getSemantics(find.text('Учить')),
        isSemantics(
          isSelected: false,
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
          label: 'Учить',
          hint: 'Вкладка 1 из 2',
        ),
      );
      semantics.dispose();
    });
  });
}
