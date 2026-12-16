import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primaryColor,
    required this.backgroundColor,
    required this.surfaceColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.dividerColor,
  });

  final Color primaryColor;
  final Color backgroundColor;
  final Color surfaceColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color dividerColor;

  static const AppColors dark = AppColors(
    primaryColor: Color(0xFF7A8F6B),
    backgroundColor: Color(0xFF121412),
    surfaceColor: Color(0xFF1B1E1B),
    textColor: Color(0xFFE8EAE6),
    secondaryTextColor: Color(0xFF9BA398),
    dividerColor: Color(0xFF2A2E2A),
  );

  static const AppColors light = AppColors(
    primaryColor: Color(0xFF5A6E4E),
    backgroundColor: Color(0xFFF6F7F4),
    surfaceColor: Color(0xFFFFFFFF),
    textColor: Color(0xFF1C201B),
    secondaryTextColor: Color(0xFF5F675C),
    dividerColor: Color(0xFFE1E4DE),
  );

  @override
  AppColors copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? textColor,
    Color? secondaryTextColor,
    Color? dividerColor,
  }) {
    return AppColors(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      textColor: textColor ?? this.textColor,
      secondaryTextColor: secondaryTextColor ?? this.secondaryTextColor,
      dividerColor: dividerColor ?? this.dividerColor,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      primaryColor: Color.lerp(primaryColor, other.primaryColor, t)!,
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      textColor: Color.lerp(textColor, other.textColor, t)!,
      secondaryTextColor:
          Color.lerp(secondaryTextColor, other.secondaryTextColor, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;
}
