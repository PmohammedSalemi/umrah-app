import 'dart:async';
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/services/adhan_player.dart';
import '../../core/services/prayer_calc.dart';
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

String _hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _clock(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, sec = s % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
}

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});
  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  bool _loading = false;
  String? _errKey;
  bool _adhanMissing = false;
  late int _day = DateTime.now().day;
  Timer? _dayTimer;

  @override
  void initState() {
    super.initState();
    // تحديث الجدول عند تغيّر اليوم
    _dayTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && DateTime.now().day != _day) setState(() => _day = DateTime.now().day);
    });
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    AdhanPlayer.stop();
    super.dispose();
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

  Future<void> _play(bool fajr) async {
    HapticFeedback.selectionClick();
    final ok = await AdhanPlayer.play(fajr: fajr);
    if (!mounted) return;
    setState(() => _adhanMissing = !ok);
  }

  Map<String, DateTime> _times(AppState app, DateTime date, PrayerMethod method) {
    final tz = DateTime.now().timeZoneOffset.inMinutes / 60.0;
    return PrayerCalc.compute(
      lat: app.userLat!,
      lng: app.userLng!,
      date: date,
      tz: tz,
      method: method,
      hanafi: app.asrHanafi,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);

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
                      child: Text(context.t('prayerTitle'),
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
                    maxWidth: 620,
                    child: app.hasLocation ? _body(context, app) : _needLocation(context),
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
          const Icon(Icons.access_time_filled_rounded, size: 54, color: AppColors.gold),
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

  Widget _body(BuildContext context, AppState app) {
    final methodId = app.prayerMethod.isEmpty
        ? suggestMethod(app.userLat!, app.userLng!)
        : app.prayerMethod;
    final method = methodById(methodId);
    final now = DateTime.now();
    final today = _times(app, now, method);
    final tomorrow = _times(app, now.add(const Duration(days: 1)), method);

    const methodKeys = {
      'makkah': 'mMakkah',
      'mwl': 'mMWL',
      'egypt': 'mEgypt',
      'karachi': 'mKarachi',
      'isna': 'mISNA',
    };

    return Column(
      children: [
        _NextCard(
          key: ValueKey('${now.year}-${now.month}-${now.day}-$methodId-${app.asrHanafi}-${app.userLat}'),
          today: today,
          tomorrow: tomorrow,
          autoAdhan: app.autoAdhan,
          onAuto: (fajr) => _play(fajr),
        ),
        const SizedBox(height: 14),
        GoldCard(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Column(
            children: [
              for (final k in prayerKeys) _row(context, k, today[k]!),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ValueListenableBuilder<bool>(
          valueListenable: AdhanPlayer.playing,
          builder: (context, playing, _) => playing
              ? TextButton.icon(
                  onPressed: AdhanPlayer.stop,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: Text(context.t('stopAdhan')),
                  style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
                )
              : const SizedBox.shrink(),
        ),
        if (_adhanMissing)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(context.t('adhanMissing'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 12.5, height: 1.5)),
          ),
        const SizedBox(height: 6),
        GoldCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('method'),
                  style: const TextStyle(
                      color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in prayerMethods)
                    ChoiceChip(
                      label: Text(context.t(methodKeys[m.id]!),
                          style: const TextStyle(fontSize: 12.5)),
                      selected: methodId == m.id,
                      onSelected: (_) => app.setPrayerMethod(m.id),
                      selectedColor: AppColors.gold.withOpacity(0.28),
                      backgroundColor: AppColors.bgDeep,
                      checkmarkColor: AppColors.gold,
                      labelStyle: const TextStyle(color: AppColors.cream),
                      side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(context.t('asrSchool'),
                  style: const TextStyle(
                      color: AppColors.goldLight, fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(context.t('asrStd')),
                    selected: !app.asrHanafi,
                    onSelected: (_) => app.setAsrHanafi(false),
                    selectedColor: AppColors.gold.withOpacity(0.28),
                    backgroundColor: AppColors.bgDeep,
                    checkmarkColor: AppColors.gold,
                    labelStyle: const TextStyle(color: AppColors.cream),
                    side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
                  ),
                  ChoiceChip(
                    label: Text(context.t('asrHanafi')),
                    selected: app.asrHanafi,
                    onSelected: (_) => app.setAsrHanafi(true),
                    selectedColor: AppColors.gold.withOpacity(0.28),
                    backgroundColor: AppColors.bgDeep,
                    checkmarkColor: AppColors.gold,
                    labelStyle: const TextStyle(color: AppColors.cream),
                    side: BorderSide(color: AppColors.gold.withOpacity(0.5)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: app.autoAdhan,
                onChanged: (v) async {
                  if (v) {
                    // نتأكد أولًا من وجود ملف الصوت
                    final ok = await AdhanPlayer.available();
                    if (!ok && mounted) setState(() => _adhanMissing = true);
                  }
                  app.setAutoAdhan(v);
                },
                activeColor: AppColors.gold,
                title: Text(context.t('autoAdhan'),
                    style: const TextStyle(fontSize: 13.5, height: 1.4)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, size: 16, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${app.userLat!.toStringAsFixed(3)}°, ${app.userLng!.toStringAsFixed(3)}°',
                      style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                    ),
                  ),
                  LocateButton(
                      loading: _loading,
                      found: true,
                      label: context.t('updateLoc'),
                      onTap: _loading ? null : _locate),
                ],
              ),
              if (_errKey != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(context.t(_errKey!),
                      style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(context.t('prayerNote'),
            style: TextStyle(
                color: AppColors.muted.withOpacity(0.8),
                fontSize: 11.5,
                fontStyle: FontStyle.italic,
                height: 1.5)),
      ],
    );
  }

  Widget _row(BuildContext context, String key, DateTime time) {
    final isSun = key == 'sunrise';
    return ListTile(
      dense: true,
      leading: Icon(
        isSun ? Icons.wb_twilight_rounded : Icons.access_time_rounded,
        color: AppColors.gold,
      ),
      title: Text(context.t(key),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_hm(time),
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.goldLight,
                  fontFeatures: [FontFeature.tabularFigures()])),
          if (!isSun)
            IconButton(
              tooltip: context.t('playAdhan'),
              onPressed: () => _play(key == 'fajr'),
              icon: const Icon(Icons.volume_up_rounded, color: AppColors.gold),
            ),
        ],
      ),
    );
  }
}

/// بطاقة الصلاة القادمة مع عدّاد تنازلي (تحدّث نفسها فقط كل ثانية)
class _NextCard extends StatefulWidget {
  final Map<String, DateTime> today, tomorrow;
  final bool autoAdhan;
  final void Function(bool fajr) onAuto;
  const _NextCard({
    super.key,
    required this.today,
    required this.tomorrow,
    required this.autoAdhan,
    required this.onAuto,
  });

  @override
  State<_NextCard> createState() => _NextCardState();
}

class _NextCardState extends State<_NextCard> {
  Timer? _t;
  final Set<String> _fired = {};

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _autoCheck();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  /// أقرب صلاة قادمة (بدون الشروق)
  (String, DateTime) _next(DateTime now) {
    for (final k in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      final t = widget.today[k]!;
      if (t.isAfter(now)) return (k, t);
    }
    return ('fajr', widget.tomorrow['fajr']!);
  }

  void _autoCheck() {
    if (!widget.autoAdhan) return;
    final now = DateTime.now();
    for (final k in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      final t = widget.today[k]!;
      final diff = now.difference(t).inSeconds;
      final id = '${t.year}-${t.month}-${t.day}-$k';
      if (diff >= 0 && diff <= 2 && !_fired.contains(id)) {
        _fired.add(id);
        widget.onAuto(k == 'fajr');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final (key, time) = _next(now);
    final left = time.difference(now);
    return GoldCard(
      glow: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(context.t('nextPrayer'),
              style: const TextStyle(
                  color: AppColors.muted, fontSize: 12.5, letterSpacing: 0.8)),
          const SizedBox(height: 6),
          Text(context.t(key),
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.goldLight)),
          const SizedBox(height: 2),
          Text(_hm(time),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(_fmt(context.t('timeLeft'), {'t': _clock(left)}),
              style: const TextStyle(
                  fontSize: 18,
                  color: AppColors.gold,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}
