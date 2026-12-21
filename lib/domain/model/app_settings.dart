import 'package:flutter/foundation.dart';

/// Script used to show Serbian text.
enum ScriptMode {
  /// Latin large, Cyrillic one line below (default).
  both,
  latinOnly,
  cyrillicOnly,
}

/// When the photo of a word is shown.
enum ImageTiming {
  immediately,
  withSerbian,
  withTranslation,
  whenExpanded,
  never,
}

/// Language a word is shown in on selection.
enum SelectionLanguage { serbian, russian, random }

/// Directions used for learning or review.
enum DirectionMode { recognition, production, both, randomOne }

/// Way to answer a closed card in learning and review.
enum AnswerMode {
  /// Type the answer on the keyboard.
  typing,

  /// Pick one of four options.
  choices,

  /// Recall it silently and open the card.
  reveal,
}

/// User settings. Defaults follow `docs/product/*.md`.
@immutable
class AppSettings {
  const new({
    this.script = ScriptMode.both,
    this.showStress = true,
    this.imageTiming = ImageTiming.withTranslation,
    this.selectionLanguage = SelectionLanguage.serbian,
    this.learningDirection = DirectionMode.production,
    this.reviewDirection = DirectionMode.production,
    this.strictCheck = false,
    this.dailyGoal = 10,
    this.masteryThresholdDays = 60,
    this.invertSwipes = false,
    this.reviewAllCategories = false,
    this.autoSpeak = false,
    this.speechRate = 0.5,
    this.voiceName,
    this.speechEngine,
    this.russianVoiceFallback = false,
    this.selectedCategoryIds = defaultCategoryIds,
    this.onboardingCompleted = false,
    this.notificationsAsked = false,
    this.gestureHintShown = false,
    this.answerMode = AnswerMode.reveal,
    this.formDrills = false,
    this.newFormsPerDay = defaultNewFormsPerDay,
    this.wallpaperColors = false,
  });

  /// Categories ticked on onboarding.
  static const defaultCategoryIds = {'first-words', 'greetings'};

  /// «Новых форм в день» (ADR 0004, decision 3).
  static const defaultNewFormsPerDay = 5;

  final ScriptMode script;
  final bool showStress;
  final ImageTiming imageTiming;
  final SelectionLanguage selectionLanguage;
  final DirectionMode learningDirection;
  final DirectionMode reviewDirection;

  /// Latin answers without diacritics are rejected when on.
  final bool strictCheck;

  /// New words to memorize per day.
  final int dailyGoal;

  /// Interval after which a card is mastered.
  final int masteryThresholdDays;

  /// Swaps the meaning of left and right swipes.
  final bool invertSwipes;

  /// Review words from all categories, not only selected ones.
  final bool reviewAllCategories;

  /// Speak a word as soon as it is shown.
  final bool autoSpeak;

  /// Speech rate, 0.0–1.0.
  final double speechRate;

  /// Text-to-speech voice; `null` for the engine default.
  final String? voiceName;

  /// Speech engine (an Android package); `null` for the first engine with a
  /// Serbian voice.
  final String? speechEngine;

  /// Read Serbian text with a Russian voice when no engine has a Serbian
  /// one; the pronunciation is approximate.
  final bool russianVoiceFallback;

  final Set<String> selectedCategoryIds;

  final bool onboardingCompleted;

  /// The notification permission was requested once.
  final bool notificationsAsked;

  /// The hint about swipes and grade buttons was shown on the first card of
  /// a session and closed with «Понятно».
  final bool gestureHintShown;

  /// Way of answering chosen last; the next closed card starts with it.
  /// [AnswerMode.reveal] leaves the card closed with «Показать ответ».
  final AnswerMode answerMode;

  /// «Тренировка форм» (ADR 0004, decision 5): form cards come in sessions.
  /// Turning it off keeps their progress.
  final bool formDrills;

  /// New form cards a day at most.
  final int newFormsPerDay;

  /// «Цвета обоев» (ADR 0005, decision 6): the accent and the light of the
  /// backdrop come from the phone's wallpaper (Android 12 and newer).
  final bool wallpaperColors;

  Duration get masteryThreshold => Duration(days: masteryThresholdDays);

  AppSettings copyWith({
    ScriptMode? script,
    bool? showStress,
    ImageTiming? imageTiming,
    SelectionLanguage? selectionLanguage,
    DirectionMode? learningDirection,
    DirectionMode? reviewDirection,
    bool? strictCheck,
    int? dailyGoal,
    int? masteryThresholdDays,
    bool? invertSwipes,
    bool? reviewAllCategories,
    bool? autoSpeak,
    double? speechRate,
    String? voiceName,
    String? speechEngine,
    bool? russianVoiceFallback,
    Set<String>? selectedCategoryIds,
    bool? onboardingCompleted,
    bool? notificationsAsked,
    bool? gestureHintShown,
    AnswerMode? answerMode,
    bool? formDrills,
    int? newFormsPerDay,
    bool? wallpaperColors,
    bool clearVoiceName = false,
    bool clearSpeechEngine = false,
  }) {
    return AppSettings(
      script: script ?? this.script,
      showStress: showStress ?? this.showStress,
      imageTiming: imageTiming ?? this.imageTiming,
      selectionLanguage: selectionLanguage ?? this.selectionLanguage,
      learningDirection: learningDirection ?? this.learningDirection,
      reviewDirection: reviewDirection ?? this.reviewDirection,
      strictCheck: strictCheck ?? this.strictCheck,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      masteryThresholdDays: masteryThresholdDays ?? this.masteryThresholdDays,
      invertSwipes: invertSwipes ?? this.invertSwipes,
      reviewAllCategories: reviewAllCategories ?? this.reviewAllCategories,
      autoSpeak: autoSpeak ?? this.autoSpeak,
      speechRate: speechRate ?? this.speechRate,
      voiceName: clearVoiceName ? null : voiceName ?? this.voiceName,
      speechEngine: clearSpeechEngine
          ? null
          : speechEngine ?? this.speechEngine,
      russianVoiceFallback: russianVoiceFallback ?? this.russianVoiceFallback,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      notificationsAsked: notificationsAsked ?? this.notificationsAsked,
      gestureHintShown: gestureHintShown ?? this.gestureHintShown,
      answerMode: answerMode ?? this.answerMode,
      formDrills: formDrills ?? this.formDrills,
      newFormsPerDay: newFormsPerDay ?? this.newFormsPerDay,
      wallpaperColors: wallpaperColors ?? this.wallpaperColors,
    );
  }
}
