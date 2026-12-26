import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/progress_ring.dart';
import 'sai_data.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

String _clock(int s) {
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = sec.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
}

class SaiScreen extends StatefulWidget {
  /// عند إتمام السعي: الرجوع إلى الرئيسية
  final VoidCallback onDone;
  const SaiScreen({super.key, required this.onDone});

  @override
  State<SaiScreen> createState() => _SaiScreenState();
}

class _SaiScreenState extends State<SaiScreen> with SingleTickerProviderStateMixin {
  Timer? _tick;
  late final AnimationController _flow;

  @override
  void initState() {
    super.initState();
    _flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && context.read<AppState>().saiRunning) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _flow.dispose();
    super.dispose();
  }

  Future<void> _confirmReset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: Text(c.t('resetConfirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.t('confirmReset'),
                  style: const TextStyle(color: AppColors.gold))),
        ],
      ),
    );
    if (ok == true && mounted) context.read<AppState>().resetSai();
  }

  Future<void> _share(AppState app) async {
    final text = _fmt(context.t('saiShareText'), {
      'n': '${app.saiTrips}',
      'm': '$saiTotal',
      't': _clock(app.saiElapsed),
    });
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.t('saiCopied'))));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final code = app.locale.languageCode;
    final trips = app.saiTrips;
    final done = trips >= saiTotal;
    final started = app.saiStarted;
    final current = done ? saiTotal : trips + 1;
    final toMarwa = current.isOdd; // الرحلات الفردية نحو المروة
    final fromName = context.t(toMarwa ? 'safa' : 'marwa');
    final toName = context.t(toMarwa ? 'marwa' : 'safa');

    final wide = Responsive.isWide(context);
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);
    final w = MediaQuery.sizeOf(context).width;
    final ringSize = wide ? 190.0 : ((w - pad * 2) * 0.46).clamp(130.0, 180.0).toDouble();

    final totalKm = (trips * saiTripMeters / 1000).toStringAsFixed(2);

    final left = Column(
      children: [
        _progressCard(context, trips, current, done),
        const SizedBox(height: 14),
        _ringCard(context, trips, current, done, toMarwa, fromName, toName, ringSize),
        const SizedBox(height: 14),
        GoldCard(
          padding: const EdgeInsets.all(8),
          child: AspectRatio(
            aspectRatio: 1.9,
            child: _SaiMap(
              flow: _flow,
              toMarwa: toMarwa,
              safa: context.t('safa'),
              marwa: context.t('marwa'),
              dest: context.t('destination'),
              showDest: !done,
              originCheck: started,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _stat(Icons.directions_walk_rounded, context.t('distThisTrip'),
                  '$saiTripMeters m'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _stat(
                  Icons.timer_outlined, context.t('timeElapsed'), _clock(app.saiElapsed)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _stat(Icons.straighten_rounded, context.t('totalOverall'),
                  '$totalKm km'),
            ),
          ],
        ),
      ],
    );

    final right = Column(
      children: [
        if (!done) ...[
          _hintCard(context, fromName, toName),
          const SizedBox(height: 14),
        ],
        done ? _doneCard(context, app) : _action(context, app, started, trips, toName),
        const SizedBox(height: 6),
        _tools(context, app, started, done, trips),
        const SizedBox(height: 12),
        _duas(context, code, current),
        const SizedBox(height: 10),
        Text(context.t('saiNote'),
            style: TextStyle(
                color: AppColors.muted.withOpacity(0.8),
                fontSize: 11.5,
                fontStyle: FontStyle.italic)),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, 96),
      child: ContentWidth(
        maxWidth: 960,
        child: Column(
          children: [
            Text(context.t('sai'),
                style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLight)),
            const SizedBox(height: 4),
            Text(context.t('saiSub'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 18),
            wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 24),
                      Expanded(child: right),
                    ],
                  )
                : Column(children: [left, const SizedBox(height: 14), right]),
          ],
        ),
      ),
    );
  }

  // ---------- تقدّم الرحلات ----------
  Widget _progressCard(BuildContext context, int trips, int current, bool done) {
    return GoldCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.route_rounded, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(context.t('tripProgress'),
                    style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight)),
              ),
              Text(
                _fmt(context.t('tripsOf'), {'n': '$trips', 'm': '$saiTotal'}),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 1; i <= saiTotal; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: i <= trips
                            ? AppColors.gold
                            : (i == current && !done
                                ? AppColors.gold.withOpacity(0.45)
                                : AppColors.gold.withOpacity(0.15)),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 1; i <= saiTotal; i++)
                Expanded(
                  child: Center(
                    child: Text('$i',
                        style: TextStyle(
                            fontSize: 11,
                            color: i == current && !done
                                ? AppColors.goldLight
                                : AppColors.muted)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- حلقة الرحلة الحالية ----------
  Widget _ringCard(BuildContext context, int trips, int current, bool done, bool toMarwa,
      String fromName, String toName, double ringSize) {
    return GoldCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(
        children: [
          ProgressRing(
            value: trips / saiTotal,
            size: ringSize,
            stroke: 9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (c, a) => ScaleTransition(
                          scale: a, child: FadeTransition(opacity: a, child: c)),
                      child: Text('$current',
                          key: ValueKey(current),
                          style: TextStyle(
                              fontSize: ringSize * 0.3,
                              fontWeight: FontWeight.w800,
                              color: AppColors.goldLight)),
                    ),
                    Text(' / $saiTotal',
                        style: TextStyle(
                            fontSize: ringSize * 0.13, color: AppColors.goldLight)),
                  ],
                ),
                Text(context.t('currentTrip'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (!done)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF14573F),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.gold.withOpacity(0.4)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.directions_walk_rounded, size: 17, color: AppColors.cream),
                  const SizedBox(width: 6),
                  Text(context.t(toMarwa ? 'towardsMarwa' : 'towardsSafa'),
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          if (!done) const SizedBox(height: 8),
          if (!done)
            Text(_fmt(context.t('fromTo'), {'a': fromName, 'b': toName}),
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String label, String value) {
    return GoldCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      radius: 18,
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.gold),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 11, height: 1.3)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _hintCard(BuildContext context, String fromName, String toName) {
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.gold, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fmt(context.t('saiNextHint'), {'a': fromName, 'b': toName}),
                  style: const TextStyle(height: 1.5, fontSize: 13.5),
                ),
                const SizedBox(height: 6),
                Text(context.t('saiGreen'),
                    style: const TextStyle(
                        color: AppColors.goldLight, height: 1.5, fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(
      BuildContext context, AppState app, bool started, int trips, String toName) {
    final last = trips == saiTotal - 1;
    final label = !started
        ? context.t('saiStart')
        : (last ? context.t('finishSai') : context.t('completeTrip'));
    final sub = !started
        ? context.t('saiStartSub')
        : _fmt(context.t('saiTapReach'), {'b': toName});
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: label,
            icon: !started ? Icons.play_arrow_rounded : Icons.check_circle_outline,
            onPressed: () {
              HapticFeedback.heavyImpact();
              if (started) {
                app.completeSaiTrip();
              } else {
                app.startSai();
              }
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
      ],
    );
  }

  Widget _tools(BuildContext context, AppState app, bool started, bool done, int trips) {
    final running = app.saiRunning;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      children: [
        TextButton.icon(
          onPressed: trips > 0
              ? () {
                  HapticFeedback.selectionClick();
                  app.undoSaiTrip();
                }
              : null,
          icon: const Icon(Icons.undo, size: 18),
          label: Text(context.t('undo')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
        TextButton.icon(
          onPressed: started ? _confirmReset : null,
          icon: const Icon(Icons.refresh, size: 18),
          label: Text(context.t('reset')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
        TextButton.icon(
          onPressed: (started && !done) ? app.toggleSaiPause : null,
          icon: Icon(running ? Icons.pause_circle_outline : Icons.play_circle_outline,
              size: 18),
          label: Text(context.t(running ? 'pause' : 'resume')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
        TextButton.icon(
          onPressed: started ? () => _share(app) : null,
          icon: const Icon(Icons.share_outlined, size: 18),
          label: Text(context.t('share')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
      ],
    );
  }

  Widget _doneCard(BuildContext context, AppState app) {
    return GoldCard(
      child: Column(
        children: [
          const Icon(Icons.verified_rounded, size: 44, color: AppColors.gold),
          const SizedBox(height: 8),
          Text(context.t('saiDone'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.goldLight)),
          const SizedBox(height: 6),
          Text(_fmt(context.t('saiDoneSub'), {'t': _clock(app.saiElapsed)}),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: context.t('home'),
              icon: Icons.home_rounded,
              onPressed: widget.onDone,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.92, 0.92), curve: Curves.easeOutBack);
  }

  // ---------- الأدعية ----------
  Widget _duas(BuildContext context, String code, int current) {
    final ar = code == 'ar';
    return Column(
      children: [
        if (current == 1)
          _duaBlock(context, ar, context.t('saiDuaStart'), saiDuaStartAr,
              context.t('saiMeanStart'), ar ? 'مسلم' : 'Muslim; Al-Baqarah 2:158'),
        _duaBlock(context, ar, context.t('saiDuaTop'), saiDuaTopAr,
            context.t('saiMeanTop'), ar ? 'مسلم' : 'Muslim'),
        _duaBlock(context, ar, context.t('saiDuaWalk'), saiDuaWalkAr,
            context.t('saiMeanWalk'), ar ? 'المؤمنون: 118' : "Al-Mu'minun 23:118"),
      ],
    );
  }

  Widget _duaBlock(BuildContext context, bool ar, String title, String arabic,
      String meaning, String ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GoldCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, size: 18, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 12,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Text(arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 20, height: 1.9)),
            ),
            if (!ar && meaning != '-' && meaning.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, height: 1.5, fontSize: 13)),
            ],
            const SizedBox(height: 8),
            Center(
              child: Text(ref, style: const TextStyle(color: AppColors.gold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

/// الخريطة: الرسم في طبقة مستقلة، والأسماء كنصوص عادية فوقها (أسرع بكثير)
class _SaiMap extends StatelessWidget {
  final Animation<double> flow;
  final bool toMarwa, showDest, originCheck;
  final String safa, marwa, dest;
  const _SaiMap({
    required this.flow,
    required this.toMarwa,
    required this.safa,
    required this.marwa,
    required this.dest,
    required this.showDest,
    required this.originCheck,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      final s = Offset(w * 0.2, h * 0.68);
      final m = Offset(w * 0.78, h * 0.34);
      final origin = toMarwa ? s : m;
      final target = toMarwa ? m : s;

      Widget label(Offset tip, double dy, String text, TextStyle style) => Positioned(
            left: tip.dx - 60,
            top: tip.dy + dy,
            width: 120,
            child: Text(text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style),
          );

      return Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: flow,
                builder: (_, __) => CustomPaint(
                  painter: _SaiMapPainter(
                    phase: flow.value,
                    toMarwa: toMarwa,
                    safa: safa,
                    marwa: marwa,
                    dest: dest,
                    showDest: showDest,
                    originCheck: originCheck,
                  ),
                ),
              ),
            ),
          ),
          label(origin, 6, toMarwa ? safa : marwa,
              const TextStyle(fontSize: 12.5, color: AppColors.cream, fontWeight: FontWeight.w600)),
          label(target, 6, toMarwa ? marwa : safa,
              const TextStyle(fontSize: 13.5, color: AppColors.goldLight, fontWeight: FontWeight.w800)),
          if (showDest)
            label(target, 24, dest,
                const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        ],
      );
    });
  }
}

/// خريطة مبسّطة: الصفا والمروة ومسار متحرك يوضح الاتجاه
class _SaiMapPainter extends CustomPainter {
  final double phase; // 0..1
  final bool toMarwa;
  final String safa, marwa, dest;
  final bool showDest;
  final bool originCheck;

  _SaiMapPainter({
    required this.phase,
    required this.toMarwa,
    required this.safa,
    required this.marwa,
    required this.dest,
    required this.showDest,
    required this.originCheck,
  });

  void _text(Canvas canvas, String text, Offset center, double size, Color color,
      {FontWeight weight = FontWeight.w600}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: size, color: color, fontWeight: weight)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 120);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy));
  }

  void _pin(Canvas canvas, Offset tip, double scale) {
    final r = 9.0 * scale;
    final head = Offset(tip.dx, tip.dy - 18 * scale);
    final body = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(head.dx - r * 0.85, head.dy + r * 0.45)
      ..lineTo(head.dx + r * 0.85, head.dy + r * 0.45)
      ..close();
    final fill = Paint()..color = AppColors.gold;
    canvas.drawPath(body, fill);
    canvas.drawCircle(head, r, fill);
    canvas.drawCircle(head, r * 0.42, Paint()..color = AppColors.bgDeep);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // خلفية الخريطة
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14));
    canvas.drawRRect(rrect, Paint()..color = AppColors.bgDeep.withOpacity(0.6));
    canvas.save();
    canvas.clipRRect(rrect);
    final grid = Paint()
      ..color = AppColors.gold.withOpacity(0.06)
      ..strokeWidth = 1;
    for (double x = 0; x < w; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x - h * 0.4, h), grid);
    }
    for (double y = 12; y < h; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(w, y), grid);
    }
    canvas.restore();

    final s = Offset(w * 0.2, h * 0.68);
    final m = Offset(w * 0.78, h * 0.34);

    // المسار
    final path = Path()
      ..moveTo(s.dx, s.dy)
      ..cubicTo(w * 0.15, h * 0.12, w * 0.62, h * 0.98, m.dx, m.dy);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = AppColors.gold.withOpacity(0.10),
    );

    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = AppColors.goldLight;
    const period = 18.0;
    final shift = (toMarwa ? phase : -phase) * period;
    for (final metric in path.computeMetrics()) {
      final len = metric.length;
      var d = -period + (((shift % period) + period) % period);
      while (d < len) {
        final a = math.max(0.0, d);
        final b = math.min(len, d + 10);
        if (b > a) canvas.drawPath(metric.extractPath(a, b), dash);
        d += period;
      }
    }

    // الوجهة: موجات حول الدبوس
    final destTip = toMarwa ? m : s;
    final originTip = toMarwa ? s : m;
    if (showDest) {
      for (var k = 0; k < 2; k++) {
        final f = (phase + k * 0.5) % 1.0;
        canvas.drawCircle(
          destTip,
          8 + 24 * f,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = AppColors.gold.withOpacity((1 - f) * 0.55),
        );
      }
    }

    _pin(canvas, originTip, 0.9);
    _pin(canvas, destTip, showDest ? 1.25 : 0.9);

    // علامة "تم" عند نقطة الانطلاق
    if (originCheck) {
      final c = originTip + const Offset(22, -30);
      canvas.drawCircle(c, 8, Paint()..color = AppColors.gold);
      final tick = Path()
        ..moveTo(c.dx - 3.5, c.dy)
        ..lineTo(c.dx - 1, c.dy + 3)
        ..lineTo(c.dx + 4, c.dy - 3);
      canvas.drawPath(
        tick,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = AppColors.bgDeep,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SaiMapPainter old) =>
      old.phase != phase ||
      old.toMarwa != toMarwa ||
      old.safa != safa ||
      old.marwa != marwa ||
      old.dest != dest ||
      old.showDest != showDest ||
      old.originCheck != originCheck;
}
