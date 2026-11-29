import 'package:flutter/material.dart';

/// An icon a person can give to an own category, with its name for screen
/// readers.
typedef CategoryIconOption = ({IconData icon, String label});

/// The small set of Material icons for own categories. A category stores
/// the key of its icon in `Category.iconName`.
abstract final class CategoryIcons {
  static const defaultName = 'folder';

  static const Map<String, CategoryIconOption> all = {
    'folder': (icon: Icons.folder_outlined, label: 'Папка'),
    'star': (icon: Icons.star_outline, label: 'Звезда'),
    'home': (icon: Icons.home_outlined, label: 'Дом'),
    'work': (icon: Icons.work_outline, label: 'Работа'),
    'food': (icon: Icons.restaurant_outlined, label: 'Еда'),
    'shop': (icon: Icons.shopping_bag_outlined, label: 'Покупки'),
    'travel': (icon: Icons.directions_bus_outlined, label: 'Транспорт'),
    'health': (icon: Icons.local_hospital_outlined, label: 'Здоровье'),
    'chat': (icon: Icons.chat_bubble_outline, label: 'Разговор'),
    'school': (icon: Icons.school_outlined, label: 'Учёба'),
    'pets': (icon: Icons.pets_outlined, label: 'Животные'),
    'favorite': (icon: Icons.favorite_outline, label: 'Любимое'),
  };

  /// The icon of [name]; the folder for an unknown or missing one.
  static IconData of(String? name) => (all[name] ?? all[defaultName]!).icon;
}
