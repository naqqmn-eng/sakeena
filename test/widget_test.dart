import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sakeena/app.dart';
import 'package:sakeena/core/services/haptic_service.dart';
import 'package:sakeena/core/services/share_service.dart';
import 'package:sakeena/core/services/url_launcher_service.dart';
import 'package:sakeena/core/services/wakelock_service.dart';
import 'package:sakeena/data/local/local_storage_service.dart';
import 'package:sakeena/data/repositories/sakeena_repository.dart';
import 'package:sakeena/features/counter/counter_controller.dart';

class _NoopHapticService implements HapticService {
  @override
  Future<void> onTap() async {}

  @override
  Future<void> onTargetReached() async {}
}

class _NoopWakelockService implements WakelockService {
  @override
  Future<void> setEnabled(bool enabled) async {}
}

class _FakeShareService implements ShareService {
  String? lastShared;

  @override
  Future<void> shareText(String text) async {
    lastShared = text;
  }
}

class _FailingUrlLauncherService implements UrlLauncherService {
  final List<String> attemptedUrls = <String>[];

  @override
  Future<bool> launchExternalUrl(String url) async {
    attemptedUrls.add(url);
    return false;
  }
}

Future<CounterController> _buildTestController() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final LocalStorageService storage = LocalStorageService(prefs);
  return CounterController(
    repository: LocalSakeenaRepository(storage),
    hapticService: _NoopHapticService(),
    wakelockService: _NoopWakelockService(),
  );
}

void main() {
  testWidgets('Home screen increments and confirms reset properly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final CounterController controller = await _buildTestController();
    await controller.setTargetCount(2);

    await tester.pumpWidget(SakeenaApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('سكينة'), findsOneWidget);
    expect(find.byKey(const Key('counter_value_text')), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tasbeeh_primary_button')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reset_counter_button')));
    await tester.pumpAndSettle();
    expect(find.text('إعادة تعيين العداد'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reset_counter_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة تعيين'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets(
    'Navigation works across all three destinations and Contact fallback',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final CounterController controller = await _buildTestController();
      final _FailingUrlLauncherService urlLauncher =
          _FailingUrlLauncherService();
      final _FakeShareService shareService = _FakeShareService();

      await tester.pumpWidget(
        SakeenaApp(
          controller: controller,
          urlLauncherService: urlLauncher,
          shareService: shareService,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('الأذكار والعداد'));
      await tester.pumpAndSettle();
      expect(find.text('الهدف اليومي للعداد'), findsOneWidget);

      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();
      expect(find.text('المظهر'), findsOneWidget);

      final Finder shareTile = find.byKey(const Key('settings_share_tile'));
      await tester.ensureVisible(shareTile);
      await tester.tap(shareTile);
      await tester.pumpAndSettle();
      expect(
        shareService.lastShared,
        contains('https://t.me/+S2Z-R-55BwQ5NmU8'),
      );

      final Finder contactTile = find.byKey(const Key('settings_contact_tile'));
      await tester.ensureVisible(contactTile);
      await tester.tap(contactTile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('telegram_contact_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('telegram_contact_button')));
      await tester.pumpAndSettle();

      expect(
        urlLauncher.attemptedUrls,
        <String>['tg://resolve?domain=U_S5S', 'https://t.me/U_S5S'],
      );
      expect(find.byKey(const Key('telegram_fallback_panel')), findsOneWidget);
      expect(
        find.byKey(const Key('copy_telegram_username_button')),
        findsOneWidget,
      );
    },
  );
}
