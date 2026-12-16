import 'package:flutter/material.dart';
import 'package:sakeena/core/services/share_service.dart';
import 'package:sakeena/core/services/url_launcher_service.dart';
import 'package:sakeena/core/theme/app_colors.dart';
import 'package:sakeena/features/adhkar/adhkar_screen.dart';
import 'package:sakeena/features/counter/counter_controller.dart';
import 'package:sakeena/features/home/home_screen.dart';
import 'package:sakeena/features/settings/settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.controller,
    required this.shareService,
    required this.urlLauncherService,
  });

  final CounterController controller;
  final ShareService shareService;
  final UrlLauncherService urlLauncherService;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _navigateToHome() {
    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: <Widget>[
          HomeScreen(controller: widget.controller),
          AdhkarScreen(
            controller: widget.controller,
            onDhikrSelected: _navigateToHome,
          ),
          SettingsScreen(
            controller: widget.controller,
            shareService: widget.shareService,
            urlLauncherService: widget.urlLauncherService,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colors.dividerColor, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.spa_outlined),
              selectedIcon: Icon(Icons.spa_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'الأذكار والعداد',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}
