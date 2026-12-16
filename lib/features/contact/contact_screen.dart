import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/services/url_launcher_service.dart';
import 'package:sakeena/core/theme/app_colors.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({
    super.key,
    required this.urlLauncherService,
  });

  final UrlLauncherService urlLauncherService;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  bool _isLaunching = false;
  bool _showFallbackCopy = false;

  Future<void> _openTelegramContact() async {
    if (_isLaunching) return;
    setState(() {
      _isLaunching = true;
    });

    bool launched = await widget.urlLauncherService
        .launchExternalUrl(AppConstants.developerTelegramDeepLink);

    if (!launched) {
      launched = await widget.urlLauncherService
          .launchExternalUrl(AppConstants.developerTelegramWebUrl);
    }

    if (!mounted) return;
    setState(() {
      _isLaunching = false;
      if (!launched) {
        _showFallbackCopy = true;
      }
    });
  }

  Future<void> _openTelegramChannel() async {
    final bool launched = await widget.urlLauncherService
        .launchExternalUrl(AppConstants.telegramChannelUrl);
    if (!launched && mounted) {
      await _copyText(
        AppConstants.telegramChannelUrl,
        'تعذر فتح القناة تلقائياً، تم نسخ رابط القناة.',
      );
    }
  }

  Future<void> _copyText(String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تواصل مع المطور'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surfaceColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'للمقترحات أو الملاحظات أو الإبلاغ عن أي مشكلة تقنية، يمكنك التواصل مباشرة عبر تيليجرام.',
                    style: TextStyle(
                      color: colors.textColor,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Text(
                        'معرّف المطور:',
                        style: TextStyle(
                          color: colors.secondaryTextColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SelectableText(
                        AppConstants.developerTelegramUsername,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: colors.primaryColor,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: const Key('telegram_contact_button'),
                onPressed: _isLaunching ? null : _openTelegramContact,
                icon: const Icon(Icons.send_outlined, size: 20),
                label: Text(
                  _isLaunching
                      ? 'جارٍ محاولة الفتح...'
                      : 'تواصل معنا عبر Telegram',
                ),
              ),
            ),
            if (_showFallbackCopy) ...<Widget>[
              const SizedBox(height: 16),
              Container(
                key: const Key('telegram_fallback_panel'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'تعذر فتح تطبيق Telegram تلقائياً على هذا الجهاز. يمكنك نسخ المعرّف وفتح Telegram يدوياً.',
                      style: TextStyle(
                        color: colors.secondaryTextColor,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('copy_telegram_username_button'),
                        onPressed: () => _copyText(
                          AppConstants.developerTelegramUsername,
                          'تم نسخ المعرّف ${AppConstants.developerTelegramUsername}',
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text(
                          'نسخ ${AppConstants.developerTelegramUsername}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Divider(color: colors.dividerColor),
            const SizedBox(height: 16),
            Text(
              'قناة التطبيق',
              style: TextStyle(
                color: colors.textColor,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('telegram_channel_button'),
                onPressed: _openTelegramChannel,
                icon: Icon(
                  Icons.campaign_outlined,
                  size: 20,
                  color: colors.primaryColor,
                ),
                label: const Text('متابعة قناة سكينة على Telegram'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
