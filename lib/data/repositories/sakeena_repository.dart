import 'package:sakeena/data/local/default_adhkar.dart';
import 'package:sakeena/data/local/local_storage_service.dart';
import 'package:sakeena/data/models/app_settings.dart';
import 'package:sakeena/data/models/dhikr.dart';

abstract class SakeenaRepository {
  AppSettings loadSettings();
  List<Dhikr> loadAllAdhkar();
  List<Dhikr> loadCustomAdhkar();

  Future<void> saveCurrentCount(int count);
  Future<void> saveSelectedDhikrId(String id);
  Future<void> saveTargetCount(int target);
  Future<void> saveThemePreference(AppThemePreference preference);
  Future<void> saveVibrationEnabled(bool enabled);
  Future<void> saveKeepScreenOn(bool enabled);
  Future<void> saveCustomAdhkar(List<Dhikr> customAdhkar);
}

class LocalSakeenaRepository implements SakeenaRepository {
  LocalSakeenaRepository(this._storage);

  final LocalStorageService _storage;

  @override
  AppSettings loadSettings() => _storage.loadSettings();

  @override
  List<Dhikr> loadCustomAdhkar() => _storage.loadCustomAdhkar();

  @override
  List<Dhikr> loadAllAdhkar() {
    final List<Dhikr> custom = _storage.loadCustomAdhkar();
    return <Dhikr>[...DefaultAdhkar.entries, ...custom];
  }

  @override
  Future<void> saveCurrentCount(int count) => _storage.saveCurrentCount(count);

  @override
  Future<void> saveSelectedDhikrId(String id) =>
      _storage.saveSelectedDhikrId(id);

  @override
  Future<void> saveTargetCount(int target) => _storage.saveTargetCount(target);

  @override
  Future<void> saveThemePreference(AppThemePreference preference) =>
      _storage.saveThemePreference(preference);

  @override
  Future<void> saveVibrationEnabled(bool enabled) =>
      _storage.saveVibrationEnabled(enabled);

  @override
  Future<void> saveKeepScreenOn(bool enabled) =>
      _storage.saveKeepScreenOn(enabled);

  @override
  Future<void> saveCustomAdhkar(List<Dhikr> customAdhkar) =>
      _storage.saveCustomAdhkar(customAdhkar);
}
