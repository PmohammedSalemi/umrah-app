/// قواعد التنبيه المكاني. منطق خالص بدون Flutter ليسهل اختباره.
import 'dart:math' as math;
import '../ihram/ihram_data.dart';

enum PlaceKind { miqat, haram, nabawi }

class GeoPlace {
  final String id, nameAr, nameEn;
  final double lat, lng;
  final PlaceKind kind;

  /// نصف قطر التنبيه بالكيلومتر (null = لا تنبيه)
  final double? alertKm;
  const GeoPlace(this.id, this.nameAr, this.nameEn, this.lat, this.lng, this.kind, this.alertKm);
}

const kMiqatAlertKm = 5.0;
const kHaramAlertKm = 1.0;

/// المواقيت الخمسة (من ihram_data) + المسجد الحرام + المسجد النبوي
final geoPlaces = <GeoPlace>[
  for (final m in miqats)
    GeoPlace(m.id, m.nameAr, m.nameEn, m.lat, m.lng, PlaceKind.miqat, kMiqatAlertKm),
  const GeoPlace('haram', 'المسجد الحرام', 'Al-Masjid al-Haram', 21.422487, 39.826206,
      PlaceKind.haram, kHaramAlertKm),
  const GeoPlace('nabawi', 'المسجد النبوي', "Al-Masjid an-Nabawi", 24.4672, 39.6111,
      PlaceKind.nabawi, null),
];

double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
  return 2 * r * math.asin(math.sqrt(a.toDouble()));
}

/// أقرب ميقات ومسافته بالكيلومتر
(GeoPlace, double) nearestMiqat(double lat, double lng) {
  late GeoPlace best;
  var bestD = double.infinity;
  for (final p in geoPlaces) {
    if (p.kind != PlaceKind.miqat) continue;
    final d = distanceKm(lat, lng, p.lat, p.lng);
    if (d < bestD) {
      bestD = d;
      best = p;
    }
  }
  return (best, bestD);
}

/// الأماكن التي يجب التنبيه عندها الآن (لم يُنبَّه عنها في هذه الرحلة)
List<GeoPlace> dueAlerts(double lat, double lng, double accuracyM, Set<String> fired) {
  final out = <GeoPlace>[];
  for (final p in geoPlaces) {
    final radius = p.alertKm;
    if (radius == null || fired.contains(p.id)) continue;
    // نتجاهل القراءات الأقل دقة من نصف قطر التنبيه
    final maxAccuracy = p.kind == PlaceKind.haram ? 500 : 2000;
    if (accuracyM > maxAccuracy) continue;
    if (distanceKm(lat, lng, p.lat, p.lng) <= radius) out.add(p);
  }
  return out;
}

/// توفير البطارية: كلما ابتعدنا عن أقرب هدف تباعدت القراءات
Duration nextCheckDelay(double lat, double lng, Set<String> fired) {
  var edge = double.infinity; // المسافة إلى حافة أقرب دائرة تنبيه متبقية
  for (final p in geoPlaces) {
    final radius = p.alertKm;
    if (radius == null || fired.contains(p.id)) continue;
    edge = math.min(edge, distanceKm(lat, lng, p.lat, p.lng) - radius);
  }
  if (edge > 150) return const Duration(minutes: 10);
  if (edge > 50) return const Duration(minutes: 5);
  if (edge > 20) return const Duration(minutes: 3);
  if (edge > 5) return const Duration(minutes: 1);
  return const Duration(seconds: 20);
}
