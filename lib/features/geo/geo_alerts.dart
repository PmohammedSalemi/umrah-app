import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/location_service.dart';
import 'geo_rules.dart';

/// يراقب الموقع بقراءات متباعدة (لا بث مستمر) وينبّه مرة واحدة لكل مكان في الرحلة.
/// يعمل والتطبيق مفتوح فقط: المتصفح لا يوفّر Geofencing في الخلفية.
class GeoAlerts extends ChangeNotifier with WidgetsBindingObserver {
  /// يعرض التنبيه، ويرجع false إن تعذّر العرض فنعيد المحاولة لاحقًا
  final bool Function(GeoPlace place) onAlert;
  GeoAlerts({required this.onAlert});

  static const _kEnabled = 'geoAlerts';
  static const _kFired = 'geoFired';

  bool enabled = true;
  bool simulating = false;
  LocStatus? error;
  double? lat, lng;
  final Set<String> _fired = {};

  SharedPreferences? _prefs;
  Timer? _timer;
  bool _busy = false;
  bool _disposed = false;

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    if (_disposed) return;
    _prefs = p;
    enabled = p.getBool(_kEnabled) ?? true;
    _fired.addAll(p.getStringList(_kFired) ?? const <String>[]);
    WidgetsBinding.instance.addObserver(this);
    notifyListeners();
    await check();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      check();
    } else if (state == AppLifecycleState.paused) {
      _timer?.cancel();
    }
  }

  /// قراءة واحدة. لا تطلب الإذن أبدًا: الطلب يأتي من ضغط المستخدم في [requestAndStart]
  Future<void> check() async {
    _timer?.cancel();
    if (_disposed || _busy || simulating || !enabled) return;
    _busy = true;
    Duration? next = const Duration(minutes: 2);
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        next = null; // ننتظر المستخدم
      } else {
        final near = lat != null &&
            nextCheckDelay(lat!, lng!, _fired) <= const Duration(minutes: 1);
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: near ? LocationAccuracy.high : LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 30),
          ),
        );
        if (!_disposed && !simulating && enabled) {
          error = null;
          _apply(pos.latitude, pos.longitude, pos.accuracy);
          next = nextCheckDelay(pos.latitude, pos.longitude, _fired);
        }
      }
    } catch (_) {
      error = LocStatus.error;
      if (!_disposed) notifyListeners();
    }
    _busy = false;
    if (next != null && !_disposed && !simulating && enabled) {
      _timer = Timer(next, check);
    }
  }

  Future<void> requestAndStart() async {
    final status = await LocationService.ensurePermission();
    if (_disposed) return;
    error = status == LocStatus.ok ? null : status;
    notifyListeners();
    if (status == LocStatus.ok) await check();
  }

  void _apply(double newLat, double newLng, double accuracy) {
    lat = newLat;
    lng = newLng;
    if (enabled) {
      for (final p in dueAlerts(newLat, newLng, accuracy, _fired)) {
        if (onAlert(p)) {
          _fired.add(p.id);
          _prefs?.setStringList(_kFired, _fired.toList());
        }
      }
    }
    notifyListeners();
  }

  Future<void> setEnabled(bool v) async {
    enabled = v;
    _timer?.cancel();
    notifyListeners();
    await _prefs?.setBool(_kEnabled, v);
    if (v) {
      if (simulating) {
        _apply(lat!, lng!, 5);
      } else {
        await requestAndStart();
      }
    }
  }

  /// رحلة جديدة: كل التنبيهات تصبح متاحة من جديد
  Future<void> resetTrip() async {
    _fired.clear();
    notifyListeners();
    await _prefs?.setStringList(_kFired, <String>[]);
  }

  // ---------- وضع الاختبار المخفي ----------
  void simulate(double newLat, double newLng) {
    simulating = true;
    _timer?.cancel();
    _apply(newLat, newLng, 5);
  }

  Future<void> stopSimulation() async {
    simulating = false;
    lat = null;
    lng = null;
    notifyListeners();
    await check();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
