import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/services/location_service.dart';
import '../../core/state/app_state.dart';

enum TrackMode { off, gps, sim }

enum FixQuality { none, good, weak, outOfRange }

/// يحسب دوران المعتمر حول الكعبة ويعدّ الأشواط تلقائيًا
class TawafTracker extends ChangeNotifier {
  final AppState app;

  static const minDist = 10.0; // أقل من هذا = ملاصق للكعبة
  static const maxDist = 400.0; // أبعد من هذا = خارج المطاف
  static const maxAcc = 35.0; // أسوأ دقة مقبولة بالمتر
  static const minMove = 2.0; // أقل حركة تُحتسب بالمتر
  static const lapThreshold = 350.0; // درجات لاعتبار الشوط مكتملًا

  TawafTracker(this.app) {
    _lastRounds = app.tawafRounds;
    app.addListener(_onApp);
  }

  TrackMode mode = TrackMode.off;
  LocStatus? error;
  bool started = false;
  double? bearing; // زاوية موقعك حول الكعبة (0-360، من الشمال)
  double? startBearing; // زاوية خط الحجر الأسود
  double lapDeg = 0; // ما قُطع من الشوط الحالي بالدرجات
  double distM = 0;
  double accuracy = 0;
  FixQuality quality = FixQuality.none;

  StreamSubscription<Position>? _sub;
  Timer? _simTimer;
  double? _lastLat, _lastLng, _lastBearing;
  int _lastRounds = 0;
  double _simBearing = 110;
  final _rnd = math.Random();

  double get progress => (lapDeg / 360).clamp(0.0, 1.0);
  double get remainingDeg => (360 - lapDeg).clamp(0.0, 360.0);
  double get remainingMeters => remainingDeg / 360 * 2 * math.pi * distM;

  // ---------- التشغيل ----------
  Future<void> startGps() async {
    stop();
    error = null;
    final st = await LocationService.ensurePermission();
    if (st != LocStatus.ok) {
      error = st;
      notifyListeners();
      return;
    }
    mode = TrackMode.gps;
    notifyListeners();
    _sub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 1,
      ),
    ).listen(
      (p) => _onFix(p.latitude, p.longitude, p.accuracy),
      onError: (_) {
        error = LocStatus.error;
        notifyListeners();
      },
    );
  }

  /// محاكاة لطائف يدور حول الكعبة بنصف قطر 32 مترًا
  void startSim() {
    stop();
    error = null;
    mode = TrackMode.sim;
    _simBearing = 110;
    started = true;
    startBearing = _simBearing;
    lapDeg = 0;
    _simTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      _simBearing = (_simBearing - 7) % 360; // عكس عقارب الساعة
      const r = 32.0;
      final rad = _simBearing * math.pi / 180;
      final jx = (_rnd.nextDouble() - 0.5) * 1.5;
      final jy = (_rnd.nextDouble() - 0.5) * 1.5;
      final dx = r * math.sin(rad) + jx;
      final dy = r * math.cos(rad) + jy;
      final lat = LocationService.kaabaLat + dy / 111320;
      final lng = LocationService.kaabaLng +
          dx / (111320 * math.cos(LocationService.kaabaLat * math.pi / 180));
      _onFix(lat, lng, 5);
    });
    notifyListeners();
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _simTimer?.cancel();
    _simTimer = null;
    mode = TrackMode.off;
    started = false;
    bearing = null;
    startBearing = null;
    lapDeg = 0;
    quality = FixQuality.none;
    _lastLat = _lastLng = _lastBearing = null;
    notifyListeners();
  }

  /// المعتمر واقف عند خط الحجر الأسود
  void markStart() {
    final b = bearing;
    if (b == null) return;
    started = true;
    startBearing = b;
    lapDeg = 0;
    _lastBearing = b;
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  // ---------- المعالجة ----------
  void _onFix(double lat, double lng, double acc) {
    final kLat = LocationService.kaabaLat, kLng = LocationService.kaabaLng;
    distM = Geolocator.distanceBetween(kLat, kLng, lat, lng);
    final b = Geolocator.bearingBetween(kLat, kLng, lat, lng) % 360;
    bearing = b;
    accuracy = acc;

    if (distM < minDist || distM > maxDist) {
      quality = FixQuality.outOfRange;
    } else if (acc > maxAcc) {
      quality = FixQuality.weak;
    } else {
      quality = FixQuality.good;
    }

    if (started && quality == FixQuality.good && app.tawafRounds < kTawafTotal) {
      final ll = _lastLat, ln = _lastLng, lb = _lastBearing;
      if (ll == null || ln == null || lb == null) {
        _lastLat = lat;
        _lastLng = lng;
        _lastBearing = b;
      } else if (Geolocator.distanceBetween(ll, ln, lat, lng) >= minMove) {
        var d = (b - lb) % 360;
        if (d > 180) d -= 360;
        final prog = -d; // عكس عقارب الساعة = نقص في الزاوية
        if (prog.abs() <= 70) {
          lapDeg = math.max(0.0, lapDeg + prog);
          if (lapDeg >= lapThreshold) _completeLap();
        }
        _lastLat = lat;
        _lastLng = lng;
        _lastBearing = b;
      }
    }
    notifyListeners();
  }

  void _completeLap() {
    _lastRounds = app.tawafRounds + 1; // حتى لا نعتبره تعديلًا يدويًا
    app.completeTawafLap();
    lapDeg = math.max(0.0, lapDeg - 360);
    HapticFeedback.heavyImpact();
  }

  /// أي تغيير يدوي في عدد الأشواط يعيد قياس الشوط الحالي من موقعك
  void _onApp() {
    if (app.tawafRounds != _lastRounds) {
      _lastRounds = app.tawafRounds;
      if (started) {
        lapDeg = 0;
        startBearing = bearing ?? startBearing;
        _lastBearing = bearing;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    app.removeListener(_onApp);
    _sub?.cancel();
    _simTimer?.cancel();
    super.dispose();
  }
}
