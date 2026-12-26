import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'skeleton.dart';

/// صورة الكعبة من assets/images/kaaba.jpg (ويُستخدم الرسم عند غياب الصورة)
class KaabaIllustration extends StatelessWidget {
  const KaabaIllustration({super.key});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/kaaba.jpg',
        fit: BoxFit.cover,
        alignment: const Alignment(0, 0.15),
        width: double.infinity,
        height: double.infinity,
        cacheWidth: 720,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, sync) {
          if (sync) return child;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (frame == null) const PulseBox(radius: 0),
              AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 450),
                child: child,
              ),
            ],
          );
        },
        errorBuilder: (_, __, ___) => const _KaabaDrawing(),
      );
}

/// رسم برمجي احتياطي للكعبة المشرفة
class _KaabaDrawing extends StatelessWidget {
  const _KaabaDrawing();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _KaabaPainter(), size: Size.infinite);
}

class _KaabaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    canvas.drawRect(
      Offset.zero & s,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B2A33), Color(0xFF2E4A47), Color(0xFFC99A4B)],
          stops: [0, 0.65, 1],
        ).createShader(Offset.zero & s),
    );

    canvas.drawCircle(Offset(w * .16, h * .18), h * .05,
        Paint()..color = AppColors.goldLight);
    canvas.drawCircle(Offset(w * .16 + h * .022, h * .18 - h * .01), h * .045,
        Paint()..color = const Color(0xFF0B2A33));

    canvas.drawRect(Rect.fromLTWH(0, h * .82, w, h * .18),
        Paint()..color = const Color(0xFFD8CBB0).withOpacity(.85));

    final minaret = Paint()..color = const Color(0xFFEDE3C8);
    final gold = Paint()..color = AppColors.gold;
    for (final x in [.07, .93]) {
      final r = Rect.fromCenter(
          center: Offset(w * x, h * .55), width: w * .035, height: h * .55);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), minaret);
      canvas.drawCircle(Offset(w * x, h * .27), w * .018, gold);
    }

    final left = w * .28, top = h * .32, fw = w * .34, fh = h * .5;
    final right = left + fw, bottom = top + fh;
    final dx = w * .14, dy = h * .05;

    canvas.drawRect(Rect.fromLTWH(left, top, fw, fh),
        Paint()..color = const Color(0xFF0D0D0D));
    final side = Path()
      ..moveTo(right, top)
      ..lineTo(right + dx, top - dy)
      ..lineTo(right + dx, bottom - dy)
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(side, Paint()..color = const Color(0xFF1C1C1C));

    final bandTop = top + fh * .12, bandH = fh * .1;
    canvas.drawRect(Rect.fromLTWH(left, bandTop, fw, bandH), gold);
    final sideBand = Path()
      ..moveTo(right, bandTop)
      ..lineTo(right + dx, bandTop - dy)
      ..lineTo(right + dx, bandTop + bandH - dy)
      ..lineTo(right, bandTop + bandH)
      ..close();
    canvas.drawPath(sideBand, Paint()..color = AppColors.goldDark);

    final door = Rect.fromLTWH(left + fw * .6, bandTop + bandH + fh * .08, fw * .22, fh * .3);
    canvas.drawRRect(RRect.fromRectAndRadius(door, const Radius.circular(3)), gold);
    canvas.drawRRect(
        RRect.fromRectAndRadius(door.deflate(fw * .02), const Radius.circular(2)),
        Paint()..color = AppColors.goldDark);

    final crowd = Paint()..color = Colors.white.withOpacity(.9);
    for (var i = 0; i < 44; i++) {
      canvas.drawCircle(
        Offset(w * .08 + i * (w * .84 / 44), h * .87 + math.sin(i * 1.7) * h * .012),
        h * .011,
        crowd,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
