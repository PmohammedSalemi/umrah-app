import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gold_card.dart';
import '../ihram/ihram_data.dart';
import '../ihram/ihram_guide.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

/// دليل المناسك: أقرب ميقات + سنن الإحرام ومحظوراته والأدعية
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final ar = app.locale.languageCode == 'ar';
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);

    Widget? miqatCard;
    if (app.hasLocation) {
      final lat = app.userLat!, lng = app.userLng!;
      final kaabaKm = LocationService.km(
          lat, lng, LocationService.kaabaLat, LocationService.kaabaLng);
      var best = miqats.first;
      var bestD = double.infinity;
      for (final m in miqats) {
        final d = LocationService.km(lat, lng, m.lat, m.lng);
        if (d < bestD) {
          bestD = d;
          best = m;
        }
      }
      miqatCard = GoldCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.location_on_rounded, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: kaabaKm < 25
                  ? Text(context.t('ihNearMakkah'), style: const TextStyle(height: 1.5))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _fmt(context.t('ihNearest'),
                              {'n': ar ? best.nameAr : best.nameEn}),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: AppColors.goldLight),
                        ),
                        const SizedBox(height: 4),
                        Text(_fmt(context.t('ihDistMiqat'), {'d': bestD.toStringAsFixed(1)})),
                        const SizedBox(height: 4),
                        Text(ar ? best.noteAr : best.noteEn,
                            style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                      ],
                    ),
            ),
          ],
        ),
      );
    }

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
                      child: Text(context.t('ritualsGuidance'),
                          style: const TextStyle(
                              fontSize: 20,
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
                    maxWidth: 760,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (miqatCard != null) ...[miqatCard, const SizedBox(height: 20)],
                        const IhramGuide(),
                      ],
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
