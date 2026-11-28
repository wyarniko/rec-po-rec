import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// The user's own words and categories, edits of built-in words, hidden
/// words and error reports. Bound to permanent word ids, so it survives
/// dictionary updates.
abstract interface class UserContentRepository {
  /// Words added by the user, with their category ids.
  Future<List<Word>> customWords();

  /// Inserts or replaces a user's word.
  Future<void> saveCustomWord(Word word);

  Future<void> deleteCustomWord(String wordId);

  Future<List<Category>> customCategories();

  Future<void> saveCustomCategory(Category category);

  /// Deletes the category; words stay and keep their other categories.
  Future<void> deleteCustomCategory(String categoryId);

  /// Extra category memberships the user gave to words (own or built-in),
  /// as word id → category ids.
  Future<Map<String, Set<String>>> extraMemberships();

  Future<void> setMembership(
    String wordId,
    String categoryId, {
    required bool member,
  });

  Future<Map<String, WordEdit>> edits();

  Future<void> saveEdit(WordEdit edit);

  /// "Вернуть исходное".
  Future<void> deleteEdit(String wordId);

  /// Built-in words deleted by the user; they can be restored.
  Future<Set<String>> hiddenWordIds();

  Future<void> setHidden(String wordId, {required bool hidden});

  Future<List<ErrorReport>> errorReports();

  Future<void> addErrorReport(ErrorReport report);

  Future<void> deleteErrorReport(String wordId);
}
