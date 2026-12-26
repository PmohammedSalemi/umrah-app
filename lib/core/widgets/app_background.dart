import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.bgGradient),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: _glow(320, AppColors.gold.withOpacity(0.10)),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: _glow(360, AppColors.surfaceLight.withOpacity(0.35)),
          ),
          child,
        ],
      ),
    );
  }

  Widget _glow(double size, Color color) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [color, Colors.transparent]),
          ),
        ),
      );
}
