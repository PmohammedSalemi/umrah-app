import 'package:flutter/material.dart';

enum ScreenType { mobile, tablet, desktop }

class Responsive {
  static const double tabletBreakpoint = 700;
  static const double desktopBreakpoint = 1100;

  static ScreenType of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= desktopBreakpoint) return ScreenType.desktop;
    if (w >= tabletBreakpoint) return ScreenType.tablet;
    return ScreenType.mobile;
  }

  static bool isWide(BuildContext context) => of(context) != ScreenType.mobile;

  /// قيمة تتغير حسب حجم الشاشة
  static T value<T>(BuildContext context, {required T mobile, T? tablet, T? desktop}) {
    switch (of(context)) {
      case ScreenType.desktop:
        return desktop ?? tablet ?? mobile;
      case ScreenType.tablet:
        return tablet ?? mobile;
      case ScreenType.mobile:
        return mobile;
    }
  }
}

/// يوسّط المحتوى ويحدد أقصى عرض له على الشاشات الكبيرة
class ContentWidth extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ContentWidth({super.key, required this.child, this.maxWidth = 520});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
