import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/sqlite/app_settings_codec.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

import '../contracts/settings_repository_contract.dart';

void main() {
  test('round-trips every field through JSON', () {
    final json = jsonDecode(
      jsonEncode(AppSettingsCodec.toJson(changedSettings)),
    ) as Map<String, Object?>;

    expect(
      settingsFields(AppSettingsCodec.fromJson(json)),
      settingsFields(changedSettings),
    );
  });

  test('leaves out a missing voice and speech engine', () {
    final json = AppSettingsCodec.toJson(const AppSettings());

    expect(json, isNot(contains('voiceName')));
    expect(json, isNot(contains('speechEngine')));
    expect(json['russianVoiceFallback'], isFalse);
  });

  test('an empty map gives the defaults', () {
    expect(
      settingsFields(AppSettingsCodec.fromJson(const {})),
      settingsFields(const AppSettings()),
    );
  });

  test('unknown keys, wrong types and unknown names take defaults', () {
    final settings = AppSettingsCodec.fromJson(const {
      'removedSetting': true,
      'script': 'glagolitic',
      'showStress': 'yes',
      'dailyGoal': 12.5,
      'selectedCategoryIds': 'first-words',
      'voiceName': 7,
      'speechEngine': false,
      'russianVoiceFallback': 'on',
      'reviewDirection': 'both',
    });

    expect(settings.script, ScriptMode.both);
    expect(settings.showStress, isTrue);
    expect(settings.dailyGoal, 10);
    expect(settings.selectedCategoryIds, AppSettings.defaultCategoryIds);
    expect(settings.voiceName, isNull);
    expect(settings.speechEngine, isNull);
    expect(settings.russianVoiceFallback, isFalse);
    expect(settings.reviewDirection, DirectionMode.both);
  });

  test('settings saved before the hint and the answer mode take defaults', () {
    final settings = AppSettingsCodec.fromJson(const {
      'onboardingCompleted': true,
      'answerMode': 'dictation',
    });

    expect(settings.gestureHintShown, isFalse);
    expect(settings.answerMode, AnswerMode.reveal);
  });

  test('settings saved before the form drills keep them off', () {
    final settings = AppSettingsCodec.fromJson(const {
      'onboardingCompleted': true,
    });

    expect(settings.formDrills, isFalse);
    expect(settings.newFormsPerDay, AppSettings.defaultNewFormsPerDay);
  });

  test('settings saved before the wallpaper colors keep the plum', () {
    final settings = AppSettingsCodec.fromJson(const {
      'onboardingCompleted': true,
    });

    expect(settings.wallpaperColors, isFalse);
  });

  test('reads a whole-number speech rate as a double', () {
    expect(AppSettingsCodec.fromJson(const {'speechRate': 1}).speechRate, 1.0);
  });
}
