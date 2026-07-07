import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/haptics.dart';

/// User preferences, persisted with SharedPreferences.
@immutable
class Settings {
  const Settings({
    this.themeMode = ThemeMode.dark,
    this.hapticsOn = true,
    this.soundOn = true,
    this.animationsOn = true,
    this.discussionSeconds = 120,
  });

  final ThemeMode themeMode;
  final bool hapticsOn;
  final bool soundOn;
  final bool animationsOn;
  final int discussionSeconds;

  Settings copyWith({
    ThemeMode? themeMode,
    bool? hapticsOn,
    bool? soundOn,
    bool? animationsOn,
    int? discussionSeconds,
  }) =>
      Settings(
        themeMode: themeMode ?? this.themeMode,
        hapticsOn: hapticsOn ?? this.hapticsOn,
        soundOn: soundOn ?? this.soundOn,
        animationsOn: animationsOn ?? this.animationsOn,
        discussionSeconds: discussionSeconds ?? this.discussionSeconds,
      );
}

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier() : super(const Settings()) {
    _load();
  }

  static const _kTheme = 'themeMode';
  static const _kHaptics = 'haptics';
  static const _kSound = 'sound';
  static const _kAnimations = 'animations';
  static const _kTimer = 'discussionSeconds';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = Settings(
      themeMode: ThemeMode.values[prefs.getInt(_kTheme) ?? ThemeMode.dark.index],
      hapticsOn: prefs.getBool(_kHaptics) ?? true,
      soundOn: prefs.getBool(_kSound) ?? true,
      animationsOn: prefs.getBool(_kAnimations) ?? true,
      discussionSeconds: prefs.getInt(_kTimer) ?? 120,
    );
    Haptics.enabled = state.hapticsOn;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTheme, state.themeMode.index);
    await prefs.setBool(_kHaptics, state.hapticsOn);
    await prefs.setBool(_kSound, state.soundOn);
    await prefs.setBool(_kAnimations, state.animationsOn);
    await prefs.setInt(_kTimer, state.discussionSeconds);
  }

  void toggleTheme() {
    state = state.copyWith(
      themeMode: state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
    );
    _save();
  }

  void setHaptics(bool v) {
    state = state.copyWith(hapticsOn: v);
    Haptics.enabled = v;
    _save();
  }

  void setSound(bool v) {
    state = state.copyWith(soundOn: v);
    _save();
  }

  void setAnimations(bool v) {
    state = state.copyWith(animationsOn: v);
    _save();
  }

  void setDiscussionSeconds(int v) {
    state = state.copyWith(discussionSeconds: v);
    _save();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, Settings>((ref) => SettingsNotifier());
