import 'package:flutter/foundation.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/services/haptic_service.dart';
import 'package:sakeena/core/services/wakelock_service.dart';
import 'package:sakeena/data/models/app_settings.dart';
import 'package:sakeena/data/models/dhikr.dart';
import 'package:sakeena/data/repositories/sakeena_repository.dart';

class CounterController extends ChangeNotifier {
  CounterController({
    required SakeenaRepository repository,
    required HapticService hapticService,
    required WakelockService wakelockService,
  })  : _repository = repository,
        _hapticService = hapticService,
        _wakelockService = wakelockService {
    _loadInitialState();
  }

  final SakeenaRepository _repository;
  final HapticService _hapticService;
  final WakelockService _wakelockService;

  late AppSettings _settings;
  late List<Dhikr> _adhkar;

  AppSettings get settings => _settings;
  List<Dhikr> get adhkar => List<Dhikr>.unmodifiable(_adhkar);

  int get currentCount => _settings.currentCount;
  int get targetCount => _settings.targetCount;
  bool get isTargetReached => _settings.currentCount >= _settings.targetCount;
  double get progress {
    if (_settings.targetCount <= 0) return 0.0;
    return (_settings.currentCount / _settings.targetCount).clamp(0.0, 1.0);
  }

  Dhikr get selectedDhikr {
    for (final Dhikr item in _adhkar) {
      if (item.id == _settings.selectedDhikrId) {
        return item;
      }
    }
    return _adhkar.first;
  }

  void _loadInitialState() {
    _adhkar = _repository.loadAllAdhkar();
    _settings = _repository.loadSettings();

    final bool exists = _adhkar.any(
      (Dhikr d) => d.id == _settings.selectedDhikrId,
    );
    if (!exists && _adhkar.isNotEmpty) {
      _settings = _settings.copyWith(selectedDhikrId: _adhkar.first.id);
      _repository.saveSelectedDhikrId(_settings.selectedDhikrId);
    }

    _wakelockService.setEnabled(_settings.keepScreenOn);
  }

  Future<void> increment() async {
    if (_settings.currentCount >= _settings.targetCount) {
      return;
    }

    final int nextCount = _settings.currentCount + 1;
    _settings = _settings.copyWith(currentCount: nextCount);
    notifyListeners();

    if (_settings.vibrationEnabled) {
      if (nextCount >= _settings.targetCount) {
        await _hapticService.onTargetReached();
      } else {
        await _hapticService.onTap();
      }
    }

    await _repository.saveCurrentCount(nextCount);
  }

  Future<void> resetCounter() async {
    if (_settings.currentCount == 0) {
      return;
    }
    _settings = _settings.copyWith(currentCount: 0);
    notifyListeners();
    await _repository.saveCurrentCount(0);
  }

  Future<void> selectDhikr(String dhikrId) async {
    final bool exists = _adhkar.any((Dhikr d) => d.id == dhikrId);
    if (!exists) {
      return;
    }
    _settings = _settings.copyWith(
      selectedDhikrId: dhikrId,
      currentCount: 0,
    );
    notifyListeners();
    await _repository.saveSelectedDhikrId(dhikrId);
    await _repository.saveCurrentCount(0);
  }

  Future<bool> setTargetCount(int newTarget) async {
    if (newTarget <= 0) {
      return false;
    }
    _settings = _settings.copyWith(
      targetCount: newTarget,
      currentCount: 0,
    );
    notifyListeners();
    await _repository.saveTargetCount(newTarget);
    await _repository.saveCurrentCount(0);
    return true;
  }

  Future<Dhikr?> addCustomDhikr({
    required String text,
    String? description,
  }) async {
    final String cleanText = text.trim();
    if (cleanText.isEmpty) {
      return null;
    }
    final String? cleanDesc =
        (description != null && description.trim().isNotEmpty)
            ? description.trim()
            : null;

    final Dhikr newDhikr = Dhikr(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      text: cleanText,
      description: cleanDesc,
      isBuiltIn: false,
    );

    _adhkar = <Dhikr>[..._adhkar, newDhikr];
    notifyListeners();
    await _persistCustomAdhkar();
    return newDhikr;
  }

  Future<bool> updateCustomDhikr({
    required String id,
    required String text,
    String? description,
  }) async {
    final String cleanText = text.trim();
    if (cleanText.isEmpty) {
      return false;
    }

    final int index = _adhkar.indexWhere((Dhikr d) => d.id == id);
    if (index == -1 || _adhkar[index].isBuiltIn) {
      return false;
    }

    final String? cleanDesc =
        (description != null && description.trim().isNotEmpty)
            ? description.trim()
            : null;

    final List<Dhikr> updated = List<Dhikr>.from(_adhkar);
    updated[index] = updated[index].copyWith(
      text: cleanText,
      description: cleanDesc,
      clearDescription: cleanDesc == null,
    );
    _adhkar = updated;
    notifyListeners();
    await _persistCustomAdhkar();
    return true;
  }

  Future<bool> deleteCustomDhikr(String id) async {
    final int index = _adhkar.indexWhere((Dhikr d) => d.id == id);
    if (index == -1 || _adhkar[index].isBuiltIn) {
      return false;
    }

    final List<Dhikr> updated =
        _adhkar.where((Dhikr d) => d.id != id).toList();
    _adhkar = updated;

    final bool wasSelected = _settings.selectedDhikrId == id;
    if (wasSelected) {
      final String fallbackId = _adhkar.isNotEmpty
          ? _adhkar.first.id
          : AppConstants.defaultDhikrId;
      _settings = _settings.copyWith(
        selectedDhikrId: fallbackId,
        currentCount: 0,
      );
    }

    notifyListeners();
    await _persistCustomAdhkar();

    if (wasSelected) {
      await _repository.saveSelectedDhikrId(_settings.selectedDhikrId);
      await _repository.saveCurrentCount(0);
    }
    return true;
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    if (_settings.themePreference == preference) return;
    _settings = _settings.copyWith(themePreference: preference);
    notifyListeners();
    await _repository.saveThemePreference(preference);
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    if (_settings.vibrationEnabled == enabled) return;
    _settings = _settings.copyWith(vibrationEnabled: enabled);
    notifyListeners();
    await _repository.saveVibrationEnabled(enabled);
  }

  Future<void> setKeepScreenOn(bool enabled) async {
    if (_settings.keepScreenOn == enabled) return;
    _settings = _settings.copyWith(keepScreenOn: enabled);
    notifyListeners();
    await _wakelockService.setEnabled(enabled);
    await _repository.saveKeepScreenOn(enabled);
  }

  Future<void> _persistCustomAdhkar() async {
    final List<Dhikr> custom =
        _adhkar.where((Dhikr d) => !d.isBuiltIn).toList();
    await _repository.saveCustomAdhkar(custom);
  }
}
