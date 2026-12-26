import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/services/qibla.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/locate_button.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

class CompassScreen extends StatefulWidget {
  const CompassScreen({super.key});
  @override
  State<CompassScreen> createState() => _CompassScreenState();
}

class _CompassScreenState extends State<CompassScreen> {
  final ValueNotifier<double?> _heading = ValueNotifier(null);
  StreamSubscription<CompassEvent>? _sub;
  Timer? _watchdog;
  bool _noSensor = false;
  bool _aligned = false;
  bool _loading = false;
  String? _errKey;

  static const _tolerance = 3.0; // درجات

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    try {
      final stream = FlutterCompass.events;
      if (stream == null) {
        _noSensor = true;
        return;
      }
      _sub = stream.listen((e) {
        final h = e.heading;
        if (h == null) return;
        _onHeading(h < 0 ? h + 360 : h);
      }, onError: (_) {
        if (mounted) setState(() => _noSensor = true);
      });
      // إن لم تصل قراءات خلال 3 ثوانٍ نعتبر أنه لا يوجد حساس (مثل المتصفح على اللابتوب)
      _watchdog = Timer(const Duration(seconds: 3), () {
        if (mounted && _heading.value == null) setState(() => _noSensor = true);
      });
    } catch (_) {
      _noSensor = true;
    }
  }

  void _onHeading(double h) {
    final cur = _heading.value;
    double next;
    if (cur == null) {
      next = h;
    } else {
      // تنعيم القراءة مع مراعاة الالتفاف عند 360
      next = (cur + Qibla.delta(h, cur) * 0.22 + 360) % 360;
    }
    _heading.value = next;
    _checkAligned(next);
  }

  void _checkAligned(double h) {
    final app = context.read<AppState>();
    if (!app.hasLocation) return;
    final q = Qibla.bearing(app.userLat!, app.userLng!);
    final ok = Qibla.delta(q, h).abs() <= _tolerance;
    if (ok != _aligned) {
      _aligned = ok;
      if (ok) HapticFeedback.mediumImpact();
      if (mounted) setState(() {});
    }
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _errKey = null;
    });
    final r = await context.read<AppState>().locateMe();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _errKey = r.ok ? null : locErrorKey(r.status);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _watchdog?.cancel();
    _heading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);
    final size = MediaQuery.sizeOf(context);
    final dial = math.min(size.width - pad * 2, math.min(size.height * 0.5, 420.0));

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.gold),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(context.t('compassTitle'),
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.goldLight)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(pad, 4, pad, 28),
                  child: ContentWidth(
                    maxWidth: 560,
                    child: app.hasLocation
                        ? _compass(context, app, dial)
                        : _needLocation(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _needLocation(BuildContext context) {
    return GoldCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(Icons.explore_rounded, size: 54, color: AppColors.gold),
          const SizedBox(height: 12),
          Text(context.t('needLoc'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 16),
          LocateButton(
              loading: _loading,
              found: false,
              label: context.t('ihLocate'),
              onTap: _loading ? null : _locate),
          if (_errKey != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(context.t(_errKey!),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12.5)),
            ),
        ],
      ),
    );
  }

  Widget _compass(BuildContext context, AppState app, double dial) {
    final q = Qibla.bearing(app.userLat!, app.userLng!);
    final km = Qibla.distanceKm(app.userLat!, app.userLng!);

    return Column(
      children: [
        Text(_fmt(context.t('qiblaBearing'), {'d': q.toStringAsFixed(1)}),
            style: const TextStyle(
                fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.goldLight)),
        const SizedBox(height: 4),
        Text(_fmt(context.t('kaabaDistance'), {'d': km.round().toString()}),
            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 18),
        SizedBox(
          width: dial,
          height: dial,
          child: ValueListenableBuilder<double?>(
            valueListenable: _heading,
            builder: (context, h, _) => _Dial(
              qibla: q,
              heading: h ?? 0,
              aligned: _aligned,
              hasHeading: h != null,
            ),
          ),
        ),
        const SizedBox(height: 18),
        ValueListenableBuilder<double?>(
          valueListenable: _heading,
          builder: (context, h, _) {
            if (h == null) return const SizedBox(height: 22);
            return Column(
              children: [
                Text(_fmt(context.t('yourHeading'), {'d': h.round().toString()}),
                    style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    context.t(_aligned ? 'qiblaAligned' : 'turnToQibla'),
                    key: ValueKey(_aligned),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: _aligned ? 18 : 14,
                        fontWeight: FontWeight.w800,
                        color: _aligned ? const Color(0xFF6EE7A8) : AppColors.cream),
                  ),
                ),
              ],
            );
          },
        ),
        if (_noSensor) ...[
          const SizedBox(height: 16),
          GoldCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sensors_off_rounded, color: Colors.orangeAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(context.t('noSensor'),
                          style: const TextStyle(height: 1.5, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(context.t('testMode'),
                    style: const TextStyle(color: AppColors.goldLight, fontSize: 12.5)),
                ValueListenableBuilder<double?>(
                  valueListenable: _heading,
                  builder: (context, h, _) => SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.gold,
                      thumbColor: AppColors.goldLight,
                      inactiveTrackColor: AppColors.gold.withOpacity(0.2),
                    ),
                    child: Slider(
                      value: (h ?? 0).clamp(0.0, 359.0),
                      min: 0,
                      max: 359,
                      onChanged: (v) {
                        _heading.value = v;
                        _checkAligned(v);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.screen_rotation_alt_rounded, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(context.t('calibrate'),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.5)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(context.t('compassNote'),
            style: TextStyle(
                color: AppColors.muted.withOpacity(0.8),
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                height: 1.5)),
      ],
    );
  }
}

/// القرص: يدور مع اتجاه الجهاز، وتبقى علامة الكعبة عند اتجاه القبلة عليه
class _Dial extends StatelessWidget {
  final double qibla, heading;
  final bool aligned, hasHeading;
  const _Dial({
    required this.qibla,
    required this.heading,
    required this.aligned,
    required this.hasHeading,
  });

  @override
  Widget build(BuildContext context) {
    final glow = aligned ? const Color(0xFF6EE7A8) : AppColors.gold;
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: glow.withOpacity(aligned ? 0.5 : 0.18), blurRadius: 28)],
          ),
        ),
        Transform.rotate(
          angle: -heading * math.pi / 180,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: _DialPainter(qibla: qibla, ring: glow),
            ),
          ),
        ),
        // مؤشر ثابت أعلى القرص (اتجاه الجهاز)
        Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: 0,
            height: 0,
            decoration: const BoxDecoration(),
            child: CustomPaint(painter: _PointerPainter(glow)),
          ),
        ),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgDeep,
            border: Border.all(color: glow, width: 2),
          ),
        ),
      ],
    );
  }
}

class _PointerPainter extends CustomPainter {
  final Color color;
  _PointerPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 20)
      ..lineTo(-10, -2)
      ..lineTo(10, -2)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) => old.color != color;
}

class _DialPainter extends CustomPainter {
  final double qibla;
  final Color ring;
  _DialPainter({required this.qibla, required this.ring});

  void _label(Canvas canvas, String text, double angleDeg, double radius, Color color,
      double fontSize) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.rotate(angleDeg * math.pi / 180);
    canvas.translate(-tp.width / 2, -radius - tp.height / 2);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 6;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(colors: [AppColors.surfaceLight, AppColors.bgDeep])
            .createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);

    // التدريجات
    final tick = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < 72; i++) {
      final major = i % 6 == 0;
      tick
        ..strokeWidth = major ? 2.2 : 1.2
        ..color = major ? AppColors.goldLight : AppColors.gold.withOpacity(0.45);
      final len = major ? 14.0 : 7.0;
      canvas.save();
      canvas.rotate(i * 5 * math.pi / 180);
      canvas.drawLine(Offset(0, -r + 8), Offset(0, -r + 8 + len), tick);
      canvas.restore();
    }

    // الجهات
    _label(canvas, 'N', 0, r - 44, const Color(0xFFFF6B6B), 20);
    _label(canvas, 'E', 90, r - 44, AppColors.cream, 16);
    _label(canvas, 'S', 180, r - 44, AppColors.cream, 16);
    _label(canvas, 'W', 270, r - 44, AppColors.cream, 16);

    // خط القبلة وعلامة الكعبة
    canvas.save();
    canvas.rotate(qibla * math.pi / 180);
    canvas.drawLine(
      Offset(0, -18),
      Offset(0, -(r - 62)),
      Paint()
        ..color = AppColors.gold.withOpacity(0.55)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    final kc = Offset(0, -(r - 40));
    final box = Rect.fromCenter(center: kc, width: 40, height: 40);
    canvas.drawCircle(kc, 29, Paint()..color = AppColors.gold.withOpacity(0.18));
    canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(5)),
        Paint()..color = const Color(0xFF0D0D0D));
    canvas.drawRect(Rect.fromLTWH(box.left, box.top + 11, 40, 6), Paint()..color = AppColors.gold);
    canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = AppColors.goldLight);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) => old.qibla != qibla || old.ring != ring;
}
