import 'package:rec_po_rec/domain/model/app_settings.dart';

/// Converts [AppSettings] to JSON-compatible values by key and back.
///
/// Reading is lenient, so settings written by another app version still
/// load: unknown keys are ignored, and a missing key, a value of the wrong
/// type or an unknown enum name takes the default.
abstract final class AppSettingsCodec {
  /// Entries with a `null` value are left out.
  static Map<String, Object> toJson(AppSettings settings) => {
    'script': settings.script.name,
    'showStress': settings.showStress,
    'imageTiming': settings.imageTiming.name,
    'selectionLanguage': settings.selectionLanguage.name,
    'learningDirection': settings.learningDirection.name,
    'reviewDirection': settings.reviewDirection.name,
    'strictCheck': settings.strictCheck,
    'dailyGoal': settings.dailyGoal,
    'masteryThresholdDays': settings.masteryThresholdDays,
    'invertSwipes': settings.invertSwipes,
    'reviewAllCategories': settings.reviewAllCategories,
    'autoSpeak': settings.autoSpeak,
    'speechRate': settings.speechRate,
    'voiceName': ?settings.voiceName,
    'speechEngine': ?settings.speechEngine,
    'russianVoiceFallback': settings.russianVoiceFallback,
    'selectedCategoryIds': settings.selectedCategoryIds.toList(),
    'onboardingCompleted': settings.onboardingCompleted,
    'notificationsAsked': settings.notificationsAsked,
    'gestureHintShown': settings.gestureHintShown,
    'answerMode': settings.answerMode.name,
    'formDrills': settings.formDrills,
    'newFormsPerDay': settings.newFormsPerDay,
    'wallpaperColors': settings.wallpaperColors,
  };

  static AppSettings fromJson(Map<String, Object?> json) {
    final read = _Reader(json, toJson(const AppSettings()));

    return AppSettings(
      script: read.choice(ScriptMode.values, 'script'),
      showStress: read.value('showStress'),
      imageTiming: read.choice(ImageTiming.values, 'imageTiming'),
      selectionLanguage: read.choice(
        SelectionLanguage.values,
        'selectionLanguage',
      ),
      learningDirection: read.choice(DirectionMode.values, 'learningDirection'),
      reviewDirection: read.choice(DirectionMode.values, 'reviewDirection'),
      strictCheck: read.value('strictCheck'),
      dailyGoal: read.value('dailyGoal'),
      masteryThresholdDays: read.value('masteryThresholdDays'),
      invertSwipes: read.value('invertSwipes'),
      reviewAllCategories: read.value('reviewAllCategories'),
      autoSpeak: read.value('autoSpeak'),
      speechRate: read.number('speechRate'),
      voiceName: read.value('voiceName'),
      speechEngine: read.value('speechEngine'),
      russianVoiceFallback: read.value('russianVoiceFallback'),
      selectedCategoryIds: read.strings('selectedCategoryIds'),
      onboardingCompleted: read.value('onboardingCompleted'),
      notificationsAsked: read.value('notificationsAsked'),
      gestureHintShown: read.value('gestureHintShown'),
      answerMode: read.choice(AnswerMode.values, 'answerMode'),
      formDrills: read.value('formDrills'),
      newFormsPerDay: read.value('newFormsPerDay'),
      wallpaperColors: read.value('wallpaperColors'),
    );
  }
}

/// Reads [_json], falling back to [_defaults] (the defaults as JSON).
class _Reader {
  const new(this._json, this._defaults);

  final Map<String, Object?> _json;

  final Map<String, Object> _defaults;

  T value<T>(String key) {
    final value = _json[key];

    return value is T ? value : _defaults[key] as T;
  }

  double number(String key) {
    final value = _json[key];

    return value is num ? value.toDouble() : _defaults[key]! as double;
  }

  T choice<T extends Enum>(List<T> values, String key) {
    final names = values.asNameMap();

    return names[_json[key]] ?? names[_defaults[key]]!;
  }

  Set<String> strings(String key) {
    final value = _json[key];

    return value is List<Object?>
        ? {...value.whereType<String>()}
        : {...(_defaults[key]! as List<String>)};
  }
}
