import 'dart:math' as math;
import 'location_service.dart';

/// حسابات القبلة بالدائرة العظمى (دقيقة رياضيًا)
class Qibla {
  /// اتجاه القبلة بالدرجات من الشمال الحقيقي (0-360)، باتجاه عقارب الساعة
  static double bearing(double lat, double lng) {
    final p1 = lat * math.pi / 180, l1 = lng * math.pi / 180;
    final p2 = LocationService.kaabaLat * math.pi / 180;
    final l2 = LocationService.kaabaLng * math.pi / 180;
    final dl = l2 - l1;
    final y = math.sin(dl) * math.cos(p2);
    final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  /// المسافة إلى الكعبة بالكيلومتر
  static double distanceKm(double lat, double lng) {
    const r = 6371.0088;
    final p1 = lat * math.pi / 180;
    final p2 = LocationService.kaabaLat * math.pi / 180;
    final dp = p2 - p1;
    final dl = (LocationService.kaabaLng - lng) * math.pi / 180;
    final a = math.pow(math.sin(dp / 2), 2) +
        math.cos(p1) * math.cos(p2) * math.pow(math.sin(dl / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  /// الفرق بين اتجاهين بالدرجات في المدى -180..180
  static double delta(double a, double b) => ((a - b + 540) % 360) - 180;
}
