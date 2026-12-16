import 'package:flutter/material.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('عن التطبيق'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.dividerColor),
              ),
              child: Column(
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/icons/sakeena_icon.png',
                      width: 72,
                      height: 72,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppConstants.appNameAr,
                    style: TextStyle(
                      color: colors.textColor,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'رفيق هادئ وبسيط للأذكار والتسبيح اليومي، يعمل بالكامل دون اتصال بالإنترنت ودون إعلانات.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.secondaryTextColor,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.dividerColor),
              ),
              child: Column(
                children: <Widget>[
                  _InfoRow(
                    label: 'الإصدار',
                    value: AppConstants.appVersion,
                    colors: colors,
                  ),
                  Divider(color: colors.dividerColor),
                  _InfoRow(
                    label: 'المطور',
                    value: AppConstants.developerTelegramUsername,
                    isLtr: true,
                    colors: colors,
                  ),
                  Divider(color: colors.dividerColor),
                  _InfoRow(
                    label: 'المعرّف',
                    value: AppConstants.packageName,
                    isLtr: true,
                    colors: colors,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppConstants.copyrightNotice,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.secondaryTextColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.colors,
    this.isLtr = false,
  });

  final String label;
  final String value;
  final AppColors colors;
  final bool isLtr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              color: colors.secondaryTextColor,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            textDirection: isLtr ? TextDirection.ltr : null,
            style: TextStyle(
              color: colors.textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
