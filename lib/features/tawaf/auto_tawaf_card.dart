import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/gold_card.dart';
import 'tawaf_tracker.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

class AutoTawafCard extends StatelessWidget {
  const AutoTawafCard({super.key});

  String _err(BuildContext c, LocStatus s) => c.t(switch (s) {
        LocStatus.serviceOff => 'ihErrOff',
        LocStatus.denied => 'ihErrDenied',
        LocStatus.deniedForever => 'ihErrForever',
        _ => 'ihErr',
      });

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TawafTracker>();
    final done = context.watch<AppState>().tawafRounds >= kTawafTotal;

    return GoldCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gps_fixed_rounded, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('atTitle'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (t.mode == TrackMode.off) ..._off(context, t) else ..._on(context, t, done),
          const SizedBox(height: 12),
          Text(context.t('atNote'),
              style: TextStyle(
                  color: AppColors.muted.withOpacity(0.8),
                  fontSize: 11,
                  fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  List<Widget> _off(BuildContext context, TawafTracker t) => [
        Text(context.t('atHint'),
            style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 13)),
        if (t.error != null) ...[
          const SizedBox(height: 10),
          Text(_err(context, t.error!),
              style: const TextStyle(color: Colors.orangeAccent)),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: context.t('atEnable'),
            icon: Icons.my_location,
            onPressed: () => t.startGps(),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: () => t.startSim(),
            icon: const Icon(Icons.science_outlined, size: 18),
            label: Text(context.t('atSim')),
            style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
          ),
        ),
      ];

  List<Widget> _on(BuildContext context, TawafTracker t, bool done) {
    final pct = (t.progress * 100).round();
    return [
      if (t.mode == TrackMode.sim) ...[
        Text(context.t('atSimOn'),
            style: const TextStyle(color: AppColors.goldLight, fontSize: 12.5)),
        const SizedBox(height: 8),
      ],
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: AspectRatio(
            aspectRatio: 1,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _MapPainter(
                  bearing: t.bearing,
                  startBearing: t.startBearing,
                  lapDeg: t.lapDeg,
                  started: t.started,
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (t.bearing == null)
        Text(context.t('atWaiting'), style: const TextStyle(color: AppColors.muted))
      else ...[
        Text(_fmt(context.t('atDistKaaba'), {'m': t.distM.round().toString()}),
            style: const TextStyle(fontSize: 13)),
        Text(_fmt(context.t('ihAccuracy'), {'m': t.accuracy.round().toString()}),
            style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        if (t.quality == FixQuality.outOfRange) ...[
          const SizedBox(height: 8),
          Text(context.t('atOut'), style: const TextStyle(color: Colors.orangeAccent)),
        ],
        if (t.quality == FixQuality.weak) ...[
          const SizedBox(height: 8),
          Text(context.t('atWeak'), style: const TextStyle(color: Colors.orangeAccent)),
        ],
      ],
      const SizedBox(height: 12),
      if (!t.started && t.bearing != null) ...[
        Text(context.t('atStartHint'),
            style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 13)),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: context.t('atStartMark'),
            icon: Icons.flag_rounded,
            onPressed: t.quality == FixQuality.outOfRange ? null : t.markStart,
          ),
        ),
      ],
      if (t.started && !done) ...[
        Text(_fmt(context.t('atLapProgress'), {'p': '$pct'}),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: t.progress,
            minHeight: 9,
            backgroundColor: AppColors.gold.withOpacity(0.15),
            valueColor: const AlwaysStoppedAnimation(AppColors.gold),
          ),
        ),
        const SizedBox(height: 6),
        Text(
            _fmt(context.t('atRemaining'), {
              'm': t.remainingMeters.round().toString(),
              'd': t.remainingDeg.round().toString(),
            }),
            style: const TextStyle(color: AppColors.goldLight, fontSize: 13)),
        const SizedBox(height: 4),
        Text(context.t('atDirection'),
            style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
      const SizedBox(height: 8),
      Row(
        children: [
          if (t.started && t.mode == TrackMode.gps)
            TextButton(
              onPressed: t.markStart,
              style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
              child: Text(context.t('atRemark')),
            ),
          const Spacer(),
          TextButton.icon(
            onPressed: t.stop,
            icon: const Icon(Icons.stop_circle_outlined, size: 18),
            label: Text(context.t('atStop')),
            style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
          ),
        ],
      ),
    ];
  }
}

/// خريطة مبسّطة للمطاف: الكعبة في الوسط، والشمال إلى الأعلى
class _MapPainter extends CustomPainter {
  final double? bearing;
  final double? startBearing;
  final double lapDeg;
  final bool started;
  _MapPainter({
    required this.bearing,
    required this.startBearing,
    required this.lapDeg,
    required this.started,
  });

  double _a(double b) => (b - 90) * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2 - 2;
    final ringR = size.width * 0.38;

    canvas.drawCircle(
      c,
      outer,
      Paint()
        ..shader = const RadialGradient(
          colors: [AppColors.surfaceLight, AppColors.bgDeep],
        ).createShader(Rect.fromCircle(center: c, radius: outer)),
    );
    canvas.drawCircle(
      c,
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.gold.withOpacity(0.3),
    );

    canvas.drawCircle(
      c,
      ringR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..color = AppColors.gold.withOpacity(0.12),
    );

    final sb = startBearing;
    if (started && sb != null && lapDeg > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ringR),
        _a(sb),
        -lapDeg * math.pi / 180,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = AppColors.gold,
      );
    }

    final k = size.width * 0.14;
    final kRect = Rect.fromCenter(center: c, width: k, height: k);
    canvas.drawRRect(
        RRect.fromRectAndRadius(kRect, const Radius.circular(3)),
        Paint()..color = const Color(0xFF0D0D0D));
    canvas.drawRect(
        Rect.fromLTWH(kRect.left, kRect.top + k * 0.25, k, k * 0.14),
        Paint()..color = AppColors.gold);

    final tp = TextPainter(
      text: const TextSpan(
          text: 'N', style: TextStyle(color: AppColors.muted, fontSize: 11)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, 6));

    if (sb != null) {
      final a = _a(sb);
      final p = c + Offset(math.cos(a), math.sin(a)) * ringR;
      canvas.drawCircle(p, 9, Paint()..color = AppColors.gold);
      canvas.drawCircle(
          p,
          9,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = AppColors.bgDeep);
    }

    final b = bearing;
    if (b != null) {
      final a = _a(b);
      final p = c + Offset(math.cos(a), math.sin(a)) * ringR;
      canvas.drawCircle(
          p,
          13,
          Paint()
            ..color = Colors.white.withOpacity(0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
      canvas.drawCircle(p, 6.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      old.bearing != bearing ||
      old.startBearing != startBearing ||
      old.lapDeg != lapDeg ||
      old.started != started;
}
