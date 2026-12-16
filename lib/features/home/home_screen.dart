import 'package:flutter/material.dart';
import 'package:sakeena/core/constants/app_constants.dart';
import 'package:sakeena/core/theme/app_colors.dart';
import 'package:sakeena/data/models/dhikr.dart';
import 'package:sakeena/features/counter/counter_controller.dart';
import 'package:sakeena/features/home/widgets/circular_progress_ring.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
  });

  final CounterController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isPressed = false;

  Future<void> _confirmAndReset() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final AppColors colors = dialogContext.appColors;
        return AlertDialog(
          backgroundColor: colors.surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.dividerColor),
          ),
          title: Text(
            'إعادة تعيين العداد',
            style: TextStyle(
              color: colors.textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'سيتم إعادة تعيين العداد الحالي إلى الصفر فقط، مع الاحتفاظ بالذكر والهدف وإعدادات التطبيق.',
            style: TextStyle(
              color: colors.secondaryTextColor,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'إلغاء',
                style: TextStyle(color: colors.secondaryTextColor),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'إعادة تعيين',
                style: TextStyle(
                  color: colors.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await widget.controller.resetCounter();
    }
  }

  Future<void> _handleTasbeehTap() async {
    await widget.controller.increment();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final Dhikr dhikr = widget.controller.selectedDhikr;
        final int current = widget.controller.currentCount;
        final int target = widget.controller.targetCount;
        final bool completed = widget.controller.isTargetReached;

        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConstants.appNameAr),
            leading: IconButton(
              key: const Key('reset_counter_button'),
              tooltip: 'إعادة تعيين العداد',
              onPressed: _confirmAndReset,
              icon: Icon(
                Icons.refresh_rounded,
                color: colors.secondaryTextColor,
              ),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double ringSize = constraints.maxHeight < 520 ? 188 : 232;
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 32).clamp(0, 2000),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: <Widget>[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceColor,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: colors.dividerColor),
                            ),
                            child: Column(
                              children: <Widget>[
                                Text(
                                  dhikr.text,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colors.textColor,
                                    fontSize:
                                        dhikr.text.length > 48 ? 18 : 22,
                                    fontWeight: FontWeight.w600,
                                    height: 1.5,
                                  ),
                                ),
                                if (dhikr.description != null &&
                                    dhikr.description!.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 6),
                                  Text(
                                    dhikr.description!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: colors.secondaryTextColor,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Spacer(),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: CircularProgressRing(
                              size: ringSize,
                              progress: widget.controller.progress,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    '$current',
                                    key: const Key('counter_value_text'),
                                    style: TextStyle(
                                      color: colors.textColor,
                                      fontSize: 54,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const <FontFeature>[
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'الهدف: $target',
                                    key: const Key('target_value_text'),
                                    style: TextStyle(
                                      color: colors.secondaryTextColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (completed) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Text(
                                      'اكتمل الهدف',
                                      style: TextStyle(
                                        color: colors.primaryColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          AnimatedScale(
                            scale: _isPressed && !completed ? 0.97 : 1.0,
                            duration: const Duration(milliseconds: 90),
                            curve: Curves.easeOut,
                            child: SizedBox(
                              width: double.infinity,
                              height: 76,
                              child: Material(
                                color: completed
                                    ? colors.surfaceColor
                                    : colors.primaryColor,
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  key: const Key('tasbeeh_primary_button'),
                                  borderRadius: BorderRadius.circular(20),
                                  onTapDown: (_) {
                                    if (!completed) {
                                      setState(() => _isPressed = true);
                                    }
                                  },
                                  onTapUp: (_) {
                                    if (_isPressed) {
                                      setState(() => _isPressed = false);
                                    }
                                  },
                                  onTapCancel: () {
                                    if (_isPressed) {
                                      setState(() => _isPressed = false);
                                    }
                                  },
                                  onTap: completed ? null : _handleTasbeehTap,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      border: completed
                                          ? Border.all(
                                              color: colors.dividerColor,
                                            )
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Text(
                                      completed
                                          ? 'اكتمل العدد'
                                          : dhikr.buttonLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: completed
                                            ? colors.secondaryTextColor
                                            : (Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? const Color(0xFF10130E)
                                                : const Color(0xFFFFFFFF)),
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
