/// Layout of the user database `user.db`, as a list of migrations.
///
/// Migration `n` (0-based) takes the database from version `n` to `n + 1`;
/// a new database runs them all. Migrations are never edited once released:
/// a change to the layout is a new migration appended to [migrations].
///
/// SQL stays within SQLite 3.18 (Android 8): no `ON CONFLICT DO UPDATE`,
/// no `RENAME COLUMN`, no window functions.
abstract final class UserSchema {
  /// Current version of the layout.
  static int get version => migrations.length;

  static const migrations = <List<String>>[_version1, _version2];

  static const _version1 = [
    // Learning progress of cards that left the "new" state. Times and
    // durations in microseconds.
    '''
    CREATE TABLE card_progress (
      word_id TEXT NOT NULL,
      direction TEXT NOT NULL,
      state TEXT NOT NULL,
      review_number INTEGER NOT NULL,
      ease REAL NOT NULL,
      interval_us INTEGER,
      due_at_us INTEGER,
      last_answered_at_us INTEGER,
      PRIMARY KEY (word_id, direction)
    )''',
    // Answer log: statistics and the streak are built from it.
    '''
    CREATE TABLE answer_log (
      id INTEGER PRIMARY KEY,
      at_us INTEGER NOT NULL,
      word_id TEXT NOT NULL,
      direction TEXT NOT NULL,
      phase TEXT NOT NULL,
      knew INTEGER NOT NULL,
      interval_before_us INTEGER,
      interval_after_us INTEGER,
      state_before TEXT,
      state_after TEXT
    )''',
    'CREATE INDEX answer_log_at ON answer_log (at_us)',
    'CREATE INDEX answer_log_card ON answer_log (word_id, direction)',
    // Settings as key → JSON value.
    'CREATE TABLE settings (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
    // The user's own words: the same columns as `words` in the dictionary.
    '''
    CREATE TABLE custom_words (
      id TEXT PRIMARY KEY NOT NULL,
      serbian TEXT NOT NULL,
      translation TEXT NOT NULL,
      frequency_rank INTEGER NOT NULL,
      part_of_speech TEXT,
      gender TEXT,
      aspect TEXT,
      aspect_pair_id TEXT,
      first_person TEXT,
      stress_index INTEGER,
      forms TEXT NOT NULL,
      examples TEXT NOT NULL,
      image TEXT,
      is_false_friend INTEGER NOT NULL,
      is_translation_unverified INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE custom_word_categories (
      word_id TEXT NOT NULL,
      category_id TEXT NOT NULL,
      position INTEGER NOT NULL,
      PRIMARY KEY (word_id, category_id)
    )''',
    '''
    CREATE INDEX custom_word_categories_category
      ON custom_word_categories (category_id)''',
    '''
    CREATE TABLE custom_categories (
      id TEXT PRIMARY KEY NOT NULL,
      title TEXT NOT NULL,
      sort_order INTEGER NOT NULL,
      icon TEXT
    )''',
    // Extra category memberships of any word, own or built-in.
    '''
    CREATE TABLE category_memberships (
      word_id TEXT NOT NULL,
      category_id TEXT NOT NULL,
      PRIMARY KEY (word_id, category_id)
    )''',
    '''
    CREATE INDEX category_memberships_category
      ON category_memberships (category_id)''',
    // Edits of built-in words; a NULL column keeps the shipped value.
    '''
    CREATE TABLE word_edits (
      word_id TEXT PRIMARY KEY NOT NULL,
      translation TEXT,
      examples TEXT,
      image TEXT
    )''',
    'CREATE TABLE hidden_words (word_id TEXT PRIMARY KEY NOT NULL)',
    '''
    CREATE TABLE error_reports (
      word_id TEXT PRIMARY KEY NOT NULL,
      at_us INTEGER NOT NULL,
      comment TEXT
    )''',
  ];

  /// Form cards (ADR 0004): their progress, and the form in the log. Rows
  /// of word cards stay as they are; their `form` is NULL.
  static const _version2 = [
    '''
    CREATE TABLE form_progress (
      word_id TEXT NOT NULL,
      form TEXT NOT NULL,
      state TEXT NOT NULL,
      review_number INTEGER NOT NULL,
      ease REAL NOT NULL,
      interval_us INTEGER,
      due_at_us INTEGER,
      last_answered_at_us INTEGER,
      PRIMARY KEY (word_id, form)
    )''',
    'ALTER TABLE answer_log ADD COLUMN form TEXT',
  ];
}
