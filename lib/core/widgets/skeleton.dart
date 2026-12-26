import 'package:flutter/material.dart';
import '../responsive/responsive.dart';
import '../theme/app_colors.dart';
import 'app_background.dart';

/// مربع نابض يظهر مكان الصور والنصوص أثناء التحميل
class PulseBox extends StatefulWidget {
  final double? width, height;
  final double radius;
  final bool circle;
  const PulseBox({super.key, this.width, this.height, this.radius = 14, this.circle = false});

  @override
  State<PulseBox> createState() => _PulseBoxState();
}

class _PulseBoxState extends State<PulseBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Box(
        pulse: _c,
        width: widget.width,
        height: widget.height,
        radius: widget.radius,
        circle: widget.circle,
      );
}

class _Box extends StatelessWidget {
  final Animation<double> pulse;
  final double? width, height;
  final double radius;
  final bool circle;
  const _Box({
    required this.pulse,
    this.width,
    this.height,
    this.radius = 14,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, __) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
          color: Color.lerp(AppColors.surface, AppColors.surfaceLight, pulse.value),
        ),
      ),
    );
  }
}

/// شاشة التحميل الأولى: تشبه الشاشة الرئيسية بمربعات باهتة نابضة
class BootSkeleton extends StatefulWidget {
  const BootSkeleton({super.key});
  @override
  State<BootSkeleton> createState() => _BootSkeletonState();
}

class _BootSkeletonState extends State<BootSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _b({double? w, double? h, double r = 16, bool circle = false}) =>
      _Box(pulse: _c, width: w, height: h, radius: r, circle: circle);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: ContentWidth(
              maxWidth: 720,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _b(w: 44, h: 44, circle: true),
                      const Spacer(),
                      _b(w: 76, h: 44, r: 22),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _b(w: 52, h: 52, circle: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _b(w: 90, h: 12, r: 6),
                            const SizedBox(height: 8),
                            _b(w: 150, h: 18, r: 8),
                          ],
                        ),
                      ),
                      _b(w: 44, h: 44, circle: true),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _b(h: 210, r: 26),
                  const SizedBox(height: 14),
                  _b(h: 96, r: 22),
                  const SizedBox(height: 12),
                  _b(h: 96, r: 22),
                  const SizedBox(height: 20),
                  _b(w: 160, h: 18, r: 8),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _b(h: 120, r: 22)),
                      const SizedBox(width: 12),
                      Expanded(child: _b(h: 120, r: 22)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
