import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'app_colors.dart';

class AppTheme {
  /// خط Cairo اختياري: إن أضفت ملفاته إلى assets/fonts يُستخدم تلقائيًا، وإلا يعود التطبيق للخط الافتراضي
  static const fontFamily = 'Cairo';

  static ThemeData build(Locale locale) {
    final base = ThemeData.dark(useMaterial3: true);
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.gold,
        secondary: AppColors.goldLight,
        surface: AppColors.surface,
        onSurface: AppColors.cream,
      ),
      textTheme: text.apply(
        bodyColor: AppColors.cream,
        displayColor: AppColors.cream,
        fontFamily: fontFamily,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
      }),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceLight,
        contentTextStyle: const TextStyle(color: AppColors.cream, fontFamily: fontFamily),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.gold.withOpacity(0.4)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.bgDeep,
        indicatorColor: AppColors.gold.withOpacity(0.18),
        labelTextStyle: WidgetStatePropertyAll(
          text.labelSmall!.copyWith(color: AppColors.cream, fontFamily: fontFamily),
        ),
      ),
    );
  }
}
