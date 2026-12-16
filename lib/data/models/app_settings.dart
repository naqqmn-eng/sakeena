import 'package:flutter/material.dart';
import 'package:sakeena/core/constants/app_constants.dart';

enum AppThemePreference {
  system,
  dark,
  light;

  ThemeMode toThemeMode() {
    switch (this) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.dark:
        return ThemeMode.dark;
      case AppThemePreference.light:
        return ThemeMode.light;
    }
  }

  static AppThemePreference fromStorage(String? value) {
    switch (value) {
      case 'system':
        return AppThemePreference.system;
      case 'light':
        return AppThemePreference.light;
      case 'dark':
      default:
        return AppThemePreference.dark;
    }
  }
}

class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.dark,
    this.vibrationEnabled = true,
    this.keepScreenOn = false,
    this.selectedDhikrId = AppConstants.defaultDhikrId,
    this.targetCount = AppConstants.defaultTargetCount,
    this.currentCount = 0,
  });

  final AppThemePreference themePreference;
  final bool vibrationEnabled;
  final bool keepScreenOn;
  final String selectedDhikrId;
  final int targetCount;
  final int currentCount;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    bool? vibrationEnabled,
    bool? keepScreenOn,
    String? selectedDhikrId,
    int? targetCount,
    int? currentCount,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      selectedDhikrId: selectedDhikrId ?? this.selectedDhikrId,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
    );
  }
}
