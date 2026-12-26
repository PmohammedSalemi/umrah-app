import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/locate_button.dart';
import '../guide/guide_screen.dart';
import '../ihram/ihram_data.dart';
import 'geo_alerts.dart';
import 'geo_rules.dart';

/// للوصول إلى الملّاح من خارج الشجرة (التنبيه قد يأتي من أي صفحة)
final appNavigatorKey = GlobalKey<NavigatorState>();

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

/// يفتح الصفحة المناسبة ثم يعرض فوقها التنبيه
bool showGeoAlert(GeoPlace place) {
  final nav = appNavigatorKey.currentState;
  if (nav == null) return false;
  final haram = place.kind == PlaceKind.haram;
  HapticFeedback.heavyImpact();
  nav.push(MaterialPageRoute(
      builder: (_) => haram ? const MosqueDuaScreen() : const GuideScreen()));
  showDialog<void>(
    context: nav.overlay!.context,
    builder: (c) => AlertDialog(
      backgroundColor: AppColors.surface,
      icon: Icon(haram ? Icons.mosque_rounded : Icons.location_on_rounded,
          color: AppColors.gold, size: 40),
      content: Text(c.t(haram ? 'geoHaramAlert' : 'geoMiqatAlert'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, height: 1.7)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.t('geoOk'), style: const TextStyle(color: AppColors.gold)),
        ),
      ],
    ),
  );
  return true;
}

/// دعاء دخول المسجد
class MosqueDuaScreen extends StatelessWidget {
  const MosqueDuaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ar = context.watch<AppState>().locale.languageCode == 'ar';
    final d = ihramDuas[4]; // دخول المسجد الحرام
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.gold),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: GoldCard(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            Text(ar ? d.titleAr : d.titleEn,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLight)),
                            const SizedBox(height: 18),
                            Text(d.arabic,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(fontSize: 24, height: 2)),
                            if (!ar) ...[
                              const SizedBox(height: 12),
                              Text(d.meaningEn,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.muted, height: 1.5)),
                            ],
                            const SizedBox(height: 12),
                            Text(ar ? d.ref : 'Muslim, Ibn Majah',
                                style: const TextStyle(color: AppColors.gold, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مؤشر الرئيسية: أقرب ميقات والمسافة
class MiqatIndicator extends StatelessWidget {
  const MiqatIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final geo = context.watch<GeoAlerts>();
    final app = context.watch<AppState>();
    final ar = app.locale.languageCode == 'ar';
    // القراءة الحية، وإلا آخر موقع حدّده المستخدم
    final lat = geo.lat ?? app.userLat, lng = geo.lng ?? app.userLng;
    final near = lat != null && lng != null ? nearestMiqat(lat, lng) : null;
    final live = geo.lat != null;

    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.near_me_rounded, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: near == null
                    ? Text(context.t('geoHint'),
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12.5, height: 1.5))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _fmt(context.t('ihNearest'),
                                {'n': ar ? near.$1.nameAr : near.$1.nameEn}),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: AppColors.goldLight),
                          ),
                          const SizedBox(height: 2),
                          Text(_fmt(context.t('geoKm'), {'d': near.$2.toStringAsFixed(1)}),
                              style: const TextStyle(fontSize: 13)),
                        ],
                      ),
              ),
            ],
          ),
          if (geo.simulating || !geo.enabled || (!live && near != null))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                context.t(geo.simulating
                    ? 'geoSim'
                    : (!geo.enabled ? 'geoOff' : 'geoSaved')),
                style: const TextStyle(color: AppColors.muted, fontSize: 11.5),
              ),
            ),
          if (geo.enabled && !live)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: LocateButton(
                loading: false,
                found: false,
                label: context.t('geoEnable'),
                onTap: () => context.read<GeoAlerts>().requestAndStart(),
              ),
            ),
          if (geo.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(context.t(locErrorKey(geo.error!)),
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// قسم الإعدادات في صفحة حسابي
class GeoSettings extends StatelessWidget {
  const GeoSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final geo = context.watch<GeoAlerts>();
    return GoldCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        children: [
          SwitchListTile(
            value: geo.enabled,
            activeColor: AppColors.gold,
            onChanged: (v) => context.read<GeoAlerts>().setEnabled(v),
            secondary: const Icon(Icons.notifications_active_rounded, color: AppColors.gold),
            title: Text(context.t('geoTitle')),
            subtitle: Text(context.t('geoMethod'),
                style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
          ),
          if (geo.error != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(context.t(locErrorKey(geo.error!)),
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
            ),
          Divider(height: 1, color: AppColors.gold.withOpacity(0.15)),
          ListTile(
            leading: const Icon(Icons.replay_rounded, color: AppColors.gold),
            title: Text(context.t('geoNewTrip')),
            onTap: () {
              context.read<GeoAlerts>().resetTrip();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(tr(context, 'resetDone', listen: false))));
            },
          ),
        ],
      ),
    );
  }
}

/// يفتح وضع الاختبار بعد 7 ضغطات متتالية على العنصر
class SecretTap extends StatefulWidget {
  final Widget child;
  const SecretTap({super.key, required this.child});

  @override
  State<SecretTap> createState() => _SecretTapState();
}

class _SecretTapState extends State<SecretTap> {
  int _taps = 0;
  DateTime _last = DateTime(2000);

  void _tap() {
    final now = DateTime.now();
    _taps = now.difference(_last) < const Duration(seconds: 2) ? _taps + 1 : 1;
    _last = now;
    if (_taps < 7) return;
    _taps = 0;
    showDialog<void>(context: context, builder: (_) => const _GeoTestDialog());
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
      behavior: HitTestBehavior.opaque, onTap: _tap, child: widget.child);
}

/// أداة للمطوّر: محاكاة الإحداثيات
class _GeoTestDialog extends StatefulWidget {
  const _GeoTestDialog();
  @override
  State<_GeoTestDialog> createState() => _GeoTestDialogState();
}

class _GeoTestDialogState extends State<_GeoTestDialog> {
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  bool _bad = false;

  @override
  void dispose() {
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  void _go(double lat, double lng) {
    final geo = context.read<GeoAlerts>();
    Navigator.pop(context);
    geo.simulate(lat, lng);
  }

  void _custom() {
    final a = double.tryParse(_lat.text.trim()), b = double.tryParse(_lng.text.trim());
    if (a == null || b == null || a.abs() > 90 || b.abs() > 180) {
      setState(() => _bad = true);
      return;
    }
    _go(a, b);
  }

  Widget _field(TextEditingController c, String label) => TextField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        decoration: InputDecoration(labelText: label, errorText: _bad ? '!' : null),
      );

  @override
  Widget build(BuildContext context) {
    final geo = context.watch<GeoAlerts>();
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: const Text('وضع الاختبار / Test mode'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // نقطة على بعد نحو نصف نصف القطر شمال المكان
                  for (final p in geoPlaces)
                    ActionChip(
                      label: Text(p.nameAr, style: const TextStyle(fontSize: 12)),
                      onPressed: () => _go(p.lat + (p.alertKm ?? 1) / 2 / 111.2, p.lng),
                    ),
                  ActionChip(
                    label: const Text('بعيدًا (الرياض)', style: TextStyle(fontSize: 12)),
                    onPressed: () => _go(24.7136, 46.6753),
                  ),
                ],
              ),
              _field(_lat, 'lat'),
              _field(_lng, 'lng'),
              TextButton(onPressed: _custom, child: const Text('محاكاة الإحداثيات')),
              TextButton(
                  onPressed: () => context.read<GeoAlerts>().resetTrip(),
                  child: const Text('إعادة كل التنبيهات')),
              if (geo.simulating)
                TextButton(
                    onPressed: () {
                      final g = context.read<GeoAlerts>();
                      Navigator.pop(context);
                      g.stopSimulation();
                    },
                    child: const Text('إيقاف المحاكاة')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
      ],
    );
  }
}
