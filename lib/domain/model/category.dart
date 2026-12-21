import 'package:flutter/foundation.dart';

/// A named set of words that can be chosen for study.
@immutable
class Category {
  const new({
    required this.id,
    required this.title,
    required this.sortOrder,
    this.groupTitle,
    this.iconName,
    this.isCustom = false,
  });

  /// Id of the built-in "Свои слова" category for the user's own words.
  static const customWordsId = 'custom-words';

  /// Id of the built-in «Буквы» category: cards for letters, not words.
  static const lettersId = 'letters';

  final String id;

  final String title;

  /// Position in the list, from simple to hard.
  final int sortOrder;

  /// Named group that joins related categories, if any.
  final String? groupTitle;

  /// Name of a Material icon chosen for a user's category.
  final String? iconName;

  /// Created by the user.
  final bool isCustom;

  /// Filled by the person: an own category or «Свои слова».
  bool get isOwn => isCustom || id == customWordsId;

  Category copyWith({String? title, String? iconName}) {
    return Category(
      id: id,
      title: title ?? this.title,
      sortOrder: sortOrder,
      groupTitle: groupTitle,
      iconName: iconName ?? this.iconName,
      isCustom: isCustom,
    );
  }

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
