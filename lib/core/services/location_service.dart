import 'package:geolocator/geolocator.dart';

enum LocStatus { ok, serviceOff, denied, deniedForever, error }

class LocResult {
  final LocStatus status;
  final double lat;
  final double lng;
  final double accuracy;
  const LocResult(this.status, {this.lat = 0, this.lng = 0, this.accuracy = 0});
  bool get ok => status == LocStatus.ok;
}

class LocationService {
  /// إحداثيات الكعبة المشرفة (تقريبية)
  static const kaabaLat = 21.422487;
  static const kaabaLng = 39.826206;

  /// المسافة بالكيلومتر بين نقطتين
  static double km(double lat1, double lng1, double lat2, double lng2) =>
      Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000;

  static Future<LocStatus> ensurePermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return LocStatus.serviceOff;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) return LocStatus.denied;
      if (perm == LocationPermission.deniedForever) return LocStatus.deniedForever;
      return LocStatus.ok;
    } catch (_) {
      return LocStatus.error;
    }
  }

  static Future<LocResult> current() async {
    final status = await ensurePermission();
    if (status != LocStatus.ok) return LocResult(status);
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      return LocResult(LocStatus.ok,
          lat: p.latitude, lng: p.longitude, accuracy: p.accuracy);
    } catch (_) {
      return const LocResult(LocStatus.error);
    }
  }
}
