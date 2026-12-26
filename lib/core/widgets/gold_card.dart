import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

class GoldCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final bool glow;

  const GoldCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = 22,
    this.glow = false,
  });

  @override
  State<GoldCard> createState() => _GoldCardState();
}

class _GoldCardState extends State<GoldCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    final card = Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.surfaceLight.withOpacity(0.95), AppColors.surface],
          ),
          border: Border.all(
            color: widget.glow ? AppColors.gold : AppColors.gold.withOpacity(0.35),
            width: widget.glow ? 1.6 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.glow
                  ? AppColors.gold.withOpacity(0.28)
                  : Colors.black.withOpacity(0.25),
              blurRadius: widget.glow ? 18 : 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: r,
          onHighlightChanged: widget.onTap == null ? null : (v) => setState(() => _down = v),
          onTap: widget.onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  widget.onTap!();
                },
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    );
    return AnimatedScale(
      scale: _down ? 0.975 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: card,
    );
  }
}
