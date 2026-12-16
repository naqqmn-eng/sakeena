import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakeena/core/services/haptic_service.dart';
import 'package:sakeena/core/services/wakelock_service.dart';
import 'package:sakeena/data/local/default_adhkar.dart';
import 'package:sakeena/data/local/local_storage_service.dart';
import 'package:sakeena/data/models/app_settings.dart';
import 'package:sakeena/data/models/dhikr.dart';
import 'package:sakeena/data/repositories/sakeena_repository.dart';
import 'package:sakeena/features/counter/counter_controller.dart';

class FakeHapticService implements HapticService {
  int tapCount = 0;
  int targetReachedCount = 0;

  @override
  Future<void> onTap() async {
    tapCount++;
  }

  @override
  Future<void> onTargetReached() async {
    targetReachedCount++;
  }
}

class FakeWakelockService implements WakelockService {
  bool? lastEnabled;

  @override
  Future<void> setEnabled(bool enabled) async {
    lastEnabled = enabled;
  }
}

Future<CounterController> _createController({
  FakeHapticService? haptic,
  FakeWakelockService? wakelock,
}) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final LocalStorageService storage = LocalStorageService(prefs);
  final SakeenaRepository repo = LocalSakeenaRepository(storage);
  return CounterController(
    repository: repo,
    hapticService: haptic ?? FakeHapticService(),
    wakelockService: wakelock ?? FakeWakelockService(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('CounterController', () {
    test('loads more than 20 built-in Adhkar and defaults to dark mode', () async {
      final CounterController controller = await _createController();

      expect(DefaultAdhkar.entries.length, greaterThan(20));
      expect(controller.adhkar.length, DefaultAdhkar.entries.length);
      expect(controller.settings.themePreference, AppThemePreference.dark);
      expect(controller.currentCount, 0);
      expect(controller.targetCount, 33);
    });

    test('increments by 1 and stops at target without exceeding', () async {
      final FakeHapticService haptic = FakeHapticService();
      final CounterController controller = await _createController(haptic: haptic);
      await controller.setTargetCount(3);

      await controller.increment();
      expect(controller.currentCount, 1);
      expect(haptic.tapCount, 1);

      await controller.increment();
      expect(controller.currentCount, 2);
      expect(haptic.tapCount, 2);

      await controller.increment();
      expect(controller.currentCount, 3);
      expect(controller.isTargetReached, isTrue);
      expect(haptic.targetReachedCount, 1);

      // Should not exceed target
      await controller.increment();
      expect(controller.currentCount, 3);
    });

    test('resets only current count while preserving dhikr, target, and settings',
        () async {
      final CounterController controller = await _createController();
      await controller.selectDhikr('builtin_02');
      await controller.setTargetCount(99);
      await controller.setVibrationEnabled(false);
      await controller.increment();
      await controller.increment();

      expect(controller.currentCount, 2);

      await controller.resetCounter();

      expect(controller.currentCount, 0);
      expect(controller.selectedDhikr.id, 'builtin_02');
      expect(controller.targetCount, 99);
      expect(controller.settings.vibrationEnabled, isFalse);
    });

    test('changing dhikr or target resets current count to zero', () async {
      final CounterController controller = await _createController();
      await controller.increment();
      await controller.increment();
      expect(controller.currentCount, 2);

      await controller.selectDhikr('builtin_03');
      expect(controller.selectedDhikr.id, 'builtin_03');
      expect(controller.currentCount, 0);

      await controller.increment();
      expect(controller.currentCount, 1);

      final bool valid = await controller.setTargetCount(100);
      expect(valid, isTrue);
      expect(controller.targetCount, 100);
      expect(controller.currentCount, 0);

      final bool invalidZero = await controller.setTargetCount(0);
      final bool invalidNegative = await controller.setTargetCount(-5);
      expect(invalidZero, isFalse);
      expect(invalidNegative, isFalse);
      expect(controller.targetCount, 100);
    });

    test('custom dhikr CRUD works and built-in entries cannot be deleted',
        () async {
      final CounterController controller = await _createController();
      final int initialCount = controller.adhkar.length;

      // Built-in cannot be deleted or edited
      final bool deletedBuiltIn = await controller.deleteCustomDhikr('builtin_01');
      final bool editedBuiltIn = await controller.updateCustomDhikr(
        id: 'builtin_01',
        text: 'تعديل مرفوض',
      );
      expect(deletedBuiltIn, isFalse);
      expect(editedBuiltIn, isFalse);

      // Add custom
      final Dhikr? added = await controller.addCustomDhikr(
        text: 'اللهم بارك لنا فيما رزقتنا',
        description: 'ذكر مخصص',
      );
      expect(added, isNotNull);
      expect(controller.adhkar.length, initialCount + 1);

      // Select and edit custom
      await controller.selectDhikr(added!.id);
      await controller.increment();
      expect(controller.selectedDhikr.id, added.id);
      expect(controller.currentCount, 1);

      final bool edited = await controller.updateCustomDhikr(
        id: added.id,
        text: 'اللهم اغفر لي',
        description: 'محدث',
      );
      expect(edited, isTrue);
      expect(controller.selectedDhikr.text, 'اللهم اغفر لي');

      // Delete selected custom -> falls back safely and resets count
      final bool deleted = await controller.deleteCustomDhikr(added.id);
      expect(deleted, isTrue);
      expect(controller.adhkar.length, initialCount);
      expect(controller.selectedDhikr.id, 'builtin_01');
      expect(controller.currentCount, 0);
    });

    test('persists counter, dhikr, target, custom adhkar, and settings',
        () async {
      final FakeWakelockService wakelock1 = FakeWakelockService();
      final CounterController first =
          await _createController(wakelock: wakelock1);

      final Dhikr? custom = await first.addCustomDhikr(text: 'ذكر محفوظ');
      await first.selectDhikr(custom!.id);
      await first.setTargetCount(500);
      await first.increment();
      await first.increment();
      await first.setThemePreference(AppThemePreference.light);
      await first.setVibrationEnabled(false);
      await first.setKeepScreenOn(true);
      expect(wakelock1.lastEnabled, isTrue);

      // Recreate controller from same SharedPreferences
      final FakeWakelockService wakelock2 = FakeWakelockService();
      final CounterController restored =
          await _createController(wakelock: wakelock2);

      expect(restored.selectedDhikr.id, custom.id);
      expect(restored.selectedDhikr.text, 'ذكر محفوظ');
      expect(restored.targetCount, 500);
      expect(restored.currentCount, 2);
      expect(restored.settings.themePreference, AppThemePreference.light);
      expect(restored.settings.vibrationEnabled, isFalse);
      expect(restored.settings.keepScreenOn, isTrue);
      expect(wakelock2.lastEnabled, isTrue);
    });
  });
}
