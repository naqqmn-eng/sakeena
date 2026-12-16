import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/data/models/app_settings.dart';
import 'package:sakeena/data/models/dhikr.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyCurrentCount = 'sakeena_current_count';
  static const String _keySelectedDhikrId = 'sakeena_selected_dhikr_id';
  static const String _keyTargetCount = 'sakeena_target_count';
  static const String _keyCustomAdhkar = 'sakeena_custom_adhkar';
  static const String _keyThemeMode = 'sakeena_theme_mode';
  static const String _keyVibrationEnabled = 'sakeena_vibration_enabled';
  static const String _keyKeepScreenOn = 'sakeena_keep_screen_on';

  AppSettings loadSettings() {
    final int target =
        _prefs.getInt(_keyTargetCount) ?? AppConstants.defaultTargetCount;
    final int safeTarget = target > 0 ? target : AppConstants.defaultTargetCount;
    final int rawCount = _prefs.getInt(_keyCurrentCount) ?? 0;
    final int safeCount = rawCount.clamp(0, safeTarget);

    return AppSettings(
      themePreference:
          AppThemePreference.fromStorage(_prefs.getString(_keyThemeMode)),
      vibrationEnabled: _prefs.getBool(_keyVibrationEnabled) ?? true,
      keepScreenOn: _prefs.getBool(_keyKeepScreenOn) ?? false,
      selectedDhikrId:
          _prefs.getString(_keySelectedDhikrId) ?? AppConstants.defaultDhikrId,
      targetCount: safeTarget,
      currentCount: safeCount,
    );
  }

  Future<void> saveCurrentCount(int count) async {
    await _prefs.setInt(_keyCurrentCount, count);
  }

  Future<void> saveSelectedDhikrId(String id) async {
    await _prefs.setString(_keySelectedDhikrId, id);
  }

  Future<void> saveTargetCount(int target) async {
    await _prefs.setInt(_keyTargetCount, target);
  }

  Future<void> saveThemePreference(AppThemePreference preference) async {
    await _prefs.setString(_keyThemeMode, preference.name);
  }

  Future<void> saveVibrationEnabled(bool enabled) async {
    await _prefs.setBool(_keyVibrationEnabled, enabled);
  }

  Future<void> saveKeepScreenOn(bool enabled) async {
    await _prefs.setBool(_keyKeepScreenOn, enabled);
  }

  List<Dhikr> loadCustomAdhkar() {
    final String? rawJson = _prefs.getString(_keyCustomAdhkar);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <Dhikr>[];
    }
    try {
      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is! List<dynamic>) {
        return <Dhikr>[];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) =>
                Dhikr.fromJson(item).copyWith(isBuiltIn: false),
          )
          .where((Dhikr d) => d.id.isNotEmpty && d.text.trim().isNotEmpty)
          .toList();
    } catch (_) {
      return <Dhikr>[];
    }
  }

  Future<void> saveCustomAdhkar(List<Dhikr> customAdhkar) async {
    final List<Map<String, dynamic>> payload = customAdhkar
        .map((Dhikr d) => d.copyWith(isBuiltIn: false).toJson())
        .toList();
    await _prefs.setString(_keyCustomAdhkar, jsonEncode(payload));
  }
}
