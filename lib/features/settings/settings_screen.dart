import 'package:flutter/material.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/services/share_service.dart';
import 'package:sakeena/core/services/url_launcher_service.dart';
import 'package:sakeena/core/theme/app_colors.dart';
import 'package:sakeena/data/models/app_settings.dart';
import 'package:sakeena/features/about/about_screen.dart';
import 'package:sakeena/features/contact/contact_screen.dart';
import 'package:sakeena/features/counter/counter_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.shareService,
    required this.urlLauncherService,
  });

  final CounterController controller;
  final ShareService shareService;
  final UrlLauncherService urlLauncherService;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final AppSettings settings = controller.settings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('الإعدادات'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: <Widget>[
              Text(
                'المظهر',
                style: TextStyle(
                  color: colors.secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _SettingsSectionCard(
                colors: colors,
                child: Column(
                  children: <Widget>[
                    _ThemeOptionTile(
                      key: const Key('theme_option_system'),
                      title: 'حسب النظام',
                      selected:
                          settings.themePreference == AppThemePreference.system,
                      onTap: () => controller
                          .setThemePreference(AppThemePreference.system),
                      colors: colors,
                    ),
                    Divider(color: colors.dividerColor),
                    _ThemeOptionTile(
                      key: const Key('theme_option_dark'),
                      title: 'الوضع الداكن',
                      selected:
                          settings.themePreference == AppThemePreference.dark,
                      onTap: () =>
                          controller.setThemePreference(AppThemePreference.dark),
                      colors: colors,
                    ),
                    Divider(color: colors.dividerColor),
                    _ThemeOptionTile(
                      key: const Key('theme_option_light'),
                      title: 'الوضع الفاتح',
                      selected:
                          settings.themePreference == AppThemePreference.light,
                      onTap: () => controller
                          .setThemePreference(AppThemePreference.light),
                      colors: colors,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'التجربة والتفاعل',
                style: TextStyle(
                  color: colors.secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _SettingsSectionCard(
                colors: colors,
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      key: const Key('vibration_switch'),
                      title: Text(
                        'الاهتزاز عند التسبيح',
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        'توفير استجابة لمسية لطيفة مع كل تسبيحة',
                        style: TextStyle(
                          color: colors.secondaryTextColor,
                          fontSize: 13,
                        ),
                      ),
                      value: settings.vibrationEnabled,
                      activeThumbColor: colors.primaryColor,
                      onChanged: controller.setVibrationEnabled,
                    ),
                    Divider(color: colors.dividerColor),
                    SwitchListTile(
                      key: const Key('wakelock_switch'),
                      title: Text(
                        'إبقاء الشاشة مضاءة',
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        'منع انطفاء الشاشة أثناء استخدام العداد',
                        style: TextStyle(
                          color: colors.secondaryTextColor,
                          fontSize: 13,
                        ),
                      ),
                      value: settings.keepScreenOn,
                      activeThumbColor: colors.primaryColor,
                      onChanged: controller.setKeepScreenOn,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'التطبيق والدعم',
                style: TextStyle(
                  color: colors.secondaryTextColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _SettingsSectionCard(
                colors: colors,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      key: const Key('settings_contact_tile'),
                      leading: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: colors.primaryColor,
                      ),
                      title: Text(
                        'تواصل مع المطور',
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_left_rounded,
                        color: colors.secondaryTextColor,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => ContactScreen(
                              urlLauncherService: urlLauncherService,
                            ),
                          ),
                        );
                      },
                    ),
                    Divider(color: colors.dividerColor),
                    ListTile(
                      key: const Key('settings_share_tile'),
                      leading: Icon(
                        Icons.share_outlined,
                        color: colors.primaryColor,
                      ),
                      title: Text(
                        'مشاركة التطبيق',
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_left_rounded,
                        color: colors.secondaryTextColor,
                      ),
                      onTap: () => shareService.shareText(AppConstants.shareText),
                    ),
                    Divider(color: colors.dividerColor),
                    ListTile(
                      key: const Key('settings_about_tile'),
                      leading: Icon(
                        Icons.info_outline_rounded,
                        color: colors.primaryColor,
                      ),
                      title: Text(
                        'عن التطبيق',
                        style: TextStyle(
                          color: colors.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_left_rounded,
                        color: colors.secondaryTextColor,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => const AboutScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.colors,
    required this.child,
  });

  final AppColors colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    required this.colors,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: colors.textColor,
          fontSize: 15,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: Icon(
        selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected ? colors.primaryColor : colors.secondaryTextColor,
      ),
      onTap: onTap,
    );
  }
}
