import 'package:rec_po_rec/app/app_services.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/memory/memory_dictionary_repository.dart';
import 'package:rec_po_rec/data/memory/memory_progress_repository.dart';
import 'package:rec_po_rec/data/memory/memory_settings_repository.dart';
import 'package:rec_po_rec/data/memory/memory_user_content_repository.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// [AppServices] over in-memory repositories, for screen tests: the given
/// dictionary, the given settings, no progress and no user content. Fill
/// progress or user content through the returned repositories before
/// pumping the screen.
AppServices memoryAppServices({
  List<Word> words = const [],
  List<Category> categories = const [],
  Map<String, List<FormSentence>> formSentences = const {},
  AppSettings settings = const AppSettings(),
  Clock clock = const SystemClock(),
}) => AppServices(
  dictionary: MemoryDictionaryRepository(
    words: words,
    categories: categories,
    formSentences: formSentences,
  ),
  progress: MemoryProgressRepository(),
  settings: MemorySettingsRepository(settings),
  userContent: MemoryUserContentRepository(),
  clock: clock,
);
