import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_screen.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';
import 'package:rec_po_rec/features/settings/settings_screen.dart';
import 'package:rec_po_rec/features/shell/glass_tab_bar.dart';
import 'package:rec_po_rec/features/stats/stats_screen.dart';

/// The four tabs of the app under the floating glass tab bar: «Учить»,
/// «Словарь», «Статистика», «Настройки». The content of a tab scrolls on
/// under the bar.
///
/// A tab is built when it is first opened and then kept, so its scroll
/// position survives switching. Back on another tab returns to «Учить».
class HomeTabs extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  _Tab _tab = _Tab.learn;

  final Set<_Tab> _opened = {_Tab.learn};

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == _Tab.learn,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _tab.index,
            children: [
              for (final tab in _Tab.values)
                if (_opened.contains(tab))
                  _TabBody(tab: tab, onSelect: _select)
                else
                  const SizedBox.shrink(),
            ],
          ),
        ),
        bottomNavigationBar: _NavigationBar(tab: _tab, onSelect: _select),
      ),
    );
  }

  void _select(_Tab tab) {
    setState(() {
      _tab = tab;
      _opened.add(tab);
    });
  }

  void _onPop(bool didPop, Object? result) {
    if (!didPop) _select(_Tab.learn);
  }
}

enum _Tab {
  learn('Учить', Icons.school_outlined, Icons.school),
  dictionary('Словарь', Icons.menu_book_outlined, Icons.menu_book),
  stats('Статистика', Icons.bar_chart_outlined, Icons.bar_chart),
  settings('Настройки', Icons.settings_outlined, Icons.settings);

  new(this.label, this.icon, this.selectedIcon);

  final String label;

  final IconData icon;

  final IconData selectedIcon;
}

class _NavigationBar extends StatelessWidget {
  const new({required this.tab, required this.onSelect});

  final _Tab tab;

  final ValueChanged<_Tab> onSelect;

  @override
  Widget build(BuildContext context) {
    return GlassTabBar(
      selectedIndex: tab.index,
      onSelected: _selectIndex,
      tabs: [
        for (final tab in _Tab.values)
          GlassTab(
            icon: tab.icon,
            selectedIcon: tab.selectedIcon,
            label: tab.label,
          ),
      ],
    );
  }

  void _selectIndex(int index) => onSelect(_Tab.values[index]);
}

class _TabBody extends StatelessWidget {
  const new({required this.tab, required this.onSelect});

  final _Tab tab;

  final ValueChanged<_Tab> onSelect;

  @override
  Widget build(BuildContext context) {
    return switch (tab) {
      _Tab.learn => HomeScreen(
        onChangeCategories: () => onSelect(_Tab.dictionary),
      ),
      _Tab.dictionary => const DictionaryScreen(),
      _Tab.stats => const StatsScreen(),
      _Tab.settings => const SettingsScreen(),
    };
  }
}
