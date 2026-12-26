import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// أيقونة خريطة مطوية مع دبوس موقع، مفهومة عالميًا
class MapPinIcon extends StatelessWidget {
  final double size;
  final Color color;
  const MapPinIcon({super.key, this.size = 26, this.color = AppColors.gold});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _MapPinPainter(color)),
      );
}

class _MapPinPainter extends CustomPainter {
  final Color color;
  _MapPinPainter(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.07
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;

    // الخريطة المطوية
    final map = Path()
      ..moveTo(w * .06, h * .30)
      ..lineTo(w * .36, h * .20)
      ..lineTo(w * .64, h * .30)
      ..lineTo(w * .94, h * .20)
      ..lineTo(w * .94, h * .78)
      ..lineTo(w * .64, h * .88)
      ..lineTo(w * .36, h * .78)
      ..lineTo(w * .06, h * .88)
      ..close();
    canvas.drawPath(map, Paint()..color = color.withOpacity(0.14));
    canvas.drawPath(map, line);
    canvas.drawLine(Offset(w * .36, h * .20), Offset(w * .36, h * .78), line);
    canvas.drawLine(Offset(w * .64, h * .30), Offset(w * .64, h * .88), line);

    // دبوس الموقع
    final pin = Path()
      ..moveTo(w * .5, h * .64)
      ..cubicTo(w * .28, h * .46, w * .32, h * .14, w * .5, h * .14)
      ..cubicTo(w * .68, h * .14, w * .72, h * .46, w * .5, h * .64)
      ..close();
    canvas.drawPath(pin, Paint()..color = color);
    canvas.drawPath(
        pin,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.04
          ..color = AppColors.bgDeep);
    canvas.drawCircle(Offset(w * .5, h * .32), w * .065, Paint()..color = AppColors.bgDeep);
  }

  @override
  bool shouldRepaint(covariant _MapPinPainter old) => old.color != color;
}
