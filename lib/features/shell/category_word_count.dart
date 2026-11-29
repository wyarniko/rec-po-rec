import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/domain/model/category.dart';

/// Number of distinct words in the categories [categoryIds]: a word in two
/// of them counts once.
int wordCountIn(WordCatalog catalog, Set<String> categoryIds) => {
  for (final word in catalog.words)
    if (word.categoryIds.any(categoryIds.contains)) word.id,
}.length;

/// Categories of the dictionary in display order, without the user's own
/// ones and «Свои слова»: the choice on onboarding.
List<Category> builtInCategories(WordCatalog catalog) => [
  for (final category in catalog.categories)
    if (!category.isCustom && category.id != Category.customWordsId) category,
];
