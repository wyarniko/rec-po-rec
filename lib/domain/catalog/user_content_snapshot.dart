import 'package:flutter/foundation.dart' show immutable;
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';

/// The user content a `WordCatalog` is built from, read at one moment.
@immutable
class UserContentSnapshot {
  const new({
    this.customWords = const [],
    this.customCategories = const [],
    this.extraMemberships = const {},
    this.edits = const {},
    this.hiddenWordIds = const {},
  });

  final List<Word> customWords;

  final List<Category> customCategories;

  /// Word id → extra category ids.
  final Map<String, Set<String>> extraMemberships;

  /// Word id → the user's edit of that built-in word.
  final Map<String, WordEdit> edits;

  final Set<String> hiddenWordIds;

  static Future<UserContentSnapshot> load(
    UserContentRepository repository,
  ) async {
    final (words, categories, memberships, edits, hidden) = await (
      repository.customWords(),
      repository.customCategories(),
      repository.extraMemberships(),
      repository.edits(),
      repository.hiddenWordIds(),
    ).wait;

    return UserContentSnapshot(
      customWords: words,
      customCategories: categories,
      extraMemberships: memberships,
      edits: edits,
      hiddenWordIds: hidden,
    );
  }
}
