import 'dart:math' as math;

class PrayerMethod {
  final String id;
  final double fajrAngle;
  final double? ishaAngle; // null = بعد المغرب بدقائق ثابتة
  final int ishaMinutes;
  const PrayerMethod(this.id, this.fajrAngle, {this.ishaAngle, this.ishaMinutes = 0});
}

const prayerMethods = <PrayerMethod>[
  PrayerMethod('makkah', 18.5, ishaMinutes: 90),
  PrayerMethod('mwl', 18, ishaAngle: 17),
  PrayerMethod('egypt', 19.5, ishaAngle: 17.5),
  PrayerMethod('karachi', 18, ishaAngle: 18),
  PrayerMethod('isna', 15, ishaAngle: 15),
];

PrayerMethod methodById(String id) =>
    prayerMethods.firstWhere((m) => m.id == id, orElse: () => prayerMethods[1]);

/// اقتراح الطريقة المناسبة حسب المنطقة
String suggestMethod(double lat, double lng) {
  if (lat >= 16 && lat <= 32.5 && lng >= 34.5 && lng <= 56) return 'makkah';
  if (lat >= 22 && lat <= 32 && lng >= 24 && lng <= 34.5) return 'egypt';
  if (lat >= 5 && lat <= 38 && lng >= 60 && lng <= 98) return 'karachi';
  if (lat >= 14 && lat <= 72 && lng >= -170 && lng <= -50) return 'isna';
  return 'mwl';
}

const prayerKeys = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

/// حساب مواقيت الصلاة فلكيًا على الجهاز (خوارزمية PrayTimes.org)
class PrayerCalc {
  static double _fix(double a, double m) => a.isNaN ? a : a - m * (a / m).floor();
  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;
  static double _sin(double x) => math.sin(_rad(x));
  static double _cos(double x) => math.cos(_rad(x));
  static double _tan(double x) => math.tan(_rad(x));
  static double _asin(double x) => _deg(math.asin(x));
  static double _acos(double x) => (x < -1 || x > 1) ? double.nan : _deg(math.acos(x));
  static double _atan2(double y, double x) => _deg(math.atan2(y, x));
  static double _acot(double x) => _deg(math.atan2(1.0, x));

  static double _julian(int y, int m, int d) {
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() + (30.6001 * (m + 1)).floor() + d + b - 1524.5;
  }

  /// (الميل الشمسي، معادلة الزمن)
  static (double, double) _sun(double jd) {
    final dd = jd - 2451545.0;
    final g = _fix(357.529 + 0.98560028 * dd, 360);
    final q = _fix(280.459 + 0.98564736 * dd, 360);
    final l = _fix(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g), 360);
    final e = 23.439 - 0.00000036 * dd;
    final ra = _fix(_atan2(_cos(e) * _sin(l), _cos(l)) / 15, 24);
    return (_asin(_sin(e) * _sin(l)), q / 15 - ra);
  }

  /// رقم الشهر الهجري (9 = رمضان) بخوارزمية الكويت
  static int hijriMonth(DateTime dt) {
    int fd(int a, int b) => (a / b).floor();
    final y = dt.year, m = dt.month, d = dt.day;
    final a = fd(m - 14, 12);
    final jd = fd(1461 * (y + 4800 + a), 4) +
        fd(367 * (m - 2 - 12 * a), 12) -
        fd(3 * fd(y + 4900 + a, 100), 4) +
        d -
        32075;
    var l = jd - 1948440 + 10632;
    final n = fd(l - 1, 10631);
    l = l - 10631 * n + 354;
    final j = fd(10985 - l, 5316) * fd(50 * l, 17719) + fd(l, 5670) * fd(43 * l, 15238);
    l = l - fd(30 - j, 15) * fd(17719 * j, 50) - fd(j, 16) * fd(15238 * j, 43) + 29;
    return fd(24 * l, 709);
  }

  /// يرجع الأوقات: fajr, sunrise, dhuhr, asr, maghrib, isha
  static Map<String, DateTime> compute({
    required double lat,
    required double lng,
    required DateTime date,
    required double tz,
    required PrayerMethod method,
    bool hanafi = false,
  }) {
    final jd = _julian(date.year, date.month, date.day) - lng / (15 * 24);

    double mid(double t) => _fix(12 - _sun(jd + t).$2, 24);
    double sat(double angle, double t, {bool ccw = false}) {
      final decl = _sun(jd + t).$1;
      final v = 1 /
          15 *
          _acos((-_sin(angle) - _sin(decl) * _sin(lat)) / (_cos(decl) * _cos(lat)));
      return mid(t) + (ccw ? -v : v);
    }

    double asr(double factor, double t) {
      final decl = _sun(jd + t).$1;
      final angle = -_acot(factor + _tan((lat - decl).abs()));
      return sat(angle, t);
    }

    var fajr = sat(method.fajrAngle, 5 / 24, ccw: true);
    var sunrise = sat(0.833, 6 / 24, ccw: true);
    var dhuhr = mid(12 / 24);
    var asrT = asr(hanafi ? 2 : 1, 13 / 24);
    final sunset = sat(0.833, 18 / 24);
    var maghrib = sunset;
    var isha = method.ishaAngle != null ? sat(method.ishaAngle!, 18 / 24) : double.nan;

    final shift = tz - lng / 15;
    fajr += shift;
    sunrise += shift;
    dhuhr += shift;
    asrT += shift;
    final sunsetS = sunset + shift;
    maghrib += shift;
    isha += shift;

    // خطوط العرض العالية: منتصف الليل عند تعذّر الحساب
    double tdiff(double a, double b) => _fix(b - a, 24);
    final night = tdiff(sunsetS, sunrise);
    double adj(double time, double base, {bool ccw = false}) {
      final portion = night / 2;
      final diff = ccw ? tdiff(time, base) : tdiff(base, time);
      if (time.isNaN || diff > portion) {
        return base + (ccw ? -portion : portion);
      }
      return time;
    }

    fajr = adj(fajr, sunrise, ccw: true);
    if (method.ishaAngle != null) {
      isha = adj(isha, sunsetS);
    } else {
      final ramadan = hijriMonth(date) == 9;
      isha = maghrib + (ramadan && method.id == 'makkah' ? 120 : method.ishaMinutes) / 60;
    }

    final base = DateTime(date.year, date.month, date.day);
    DateTime dt(double h) =>
        h.isNaN ? base.add(const Duration(hours: 12)) : base.add(Duration(minutes: (h * 60).round()));

    return {
      'fajr': dt(fajr),
      'sunrise': dt(sunrise),
      'dhuhr': dt(dhuhr),
      'asr': dt(asrT),
      'maghrib': dt(maghrib),
      'isha': dt(isha),
    };
  }
}
