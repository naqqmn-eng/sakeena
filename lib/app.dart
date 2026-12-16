import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/services/share_service.dart';
import 'package:sakeena/core/services/url_launcher_service.dart';
import 'package:sakeena/core/theme/app_theme.dart';
import 'package:sakeena/features/counter/counter_controller.dart';
import 'package:sakeena/features/shell/main_shell.dart';

class SakeenaApp extends StatelessWidget {
  const SakeenaApp({
    super.key,
    required this.controller,
    this.shareService = const FlutterShareService(),
    this.urlLauncherService = const FlutterUrlLauncherService(),
  });

  final CounterController controller;
  final ShareService shareService;
  final UrlLauncherService urlLauncherService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          title: AppConstants.appNameAr,
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const <Locale>[Locale('ar')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: controller.settings.themePreference.toThemeMode(),
          builder: (BuildContext context, Widget? child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: MainShell(
            controller: controller,
            shareService: shareService,
            urlLauncherService: urlLauncherService,
          ),
        );
      },
    );
  }
}
