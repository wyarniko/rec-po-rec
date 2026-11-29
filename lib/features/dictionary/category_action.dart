import 'package:flutter/material.dart';

/// What can be done with a category from its menu.
enum CategoryAction {
  reset('Сбросить прогресс', Icons.restart_alt),
  rename('Переименовать', Icons.edit_outlined),
  clear('Очистить', Icons.playlist_remove),
  delete('Удалить', Icons.delete_outline);

  new(this.label, this.icon);

  final String label;

  final IconData icon;
}
