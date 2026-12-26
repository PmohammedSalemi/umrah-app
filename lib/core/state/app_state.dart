import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n_loader.dart';
import '../services/location_service.dart';
import '../l10n/languages.dart';

const kTawafTotal = 7;
const kSaiTotal = 7;

class AppState extends ChangeNotifier {
  Locale locale = const Locale('ar');
  bool onboarded = false;
  int tawafRounds = 0;

  // آخر موقع حدّده المستخدم (من صفحة اللغة الأولى)
  double? userLat, userLng;
  double userAcc = 0;
  bool get hasLocation => userLat != null && userLng != null;

  void setUserLocation(double lat, double lng, double acc) {
    userLat = lat;
    userLng = lng;
    userAcc = acc;
    notifyListeners();
    _prefs.setDouble('uLat', lat);
    _prefs.setDouble('uLng', lng);
  }

  /// يحدّد موقع المستخدم الفعلي ويحفظه
  Future<LocResult> locateMe() async {
    final r = await LocationService.current();
    if (r.ok) setUserLocation(r.lat, r.lng, r.accuracy);
    return r;
  }
  late SharedPreferences _prefs;

  /// اللغة التي يفهمها Flutter لعناصر النظام (التواريخ، الأزرار...)
  Locale get materialLocale =>
      materialUnsupported.contains(locale.languageCode) ? const Locale('en') : locale;

  bool get isRtl => languageByCode(locale.languageCode).rtl;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs.getString('lang') ?? 'ar';
    locale = Locale(supportedLangs.contains(saved) ? saved : 'ar');
    onboarded = _prefs.getBool('onboarded') ?? false;
    tawafRounds = (_prefs.getInt('tawafRounds') ?? 0).clamp(0, kTawafTotal);
    saiTrips = (_prefs.getInt('saiTrips') ?? 0).clamp(0, kSaiTotal);
    _saiBase = _prefs.getInt('saiBase') ?? 0;
    _saiStartMs = _prefs.getInt('saiStartMs') ?? 0;
    userName = _prefs.getString('userName') ?? '';
    userLat = _prefs.getDouble('uLat');
    userLng = _prefs.getDouble('uLng');
    prayerMethod = _prefs.getString('prayerMethod') ?? '';
    asrHanafi = _prefs.getBool('asrHanafi') ?? false;
    autoAdhan = _prefs.getBool('autoAdhan') ?? false;
    fontScale = (_prefs.getDouble('fontScale') ?? 1.0).clamp(0.85, 1.4);
    favorites = (_prefs.getStringList('favs') ?? <String>[]).toSet();
    await L10n.load(locale.languageCode);
  }

  Future<void> setLocale(String code) async {
    await L10n.load(code); // نحمّل نصوص اللغة أولًا ثم نحدّث الواجهة
    locale = Locale(code);
    await _prefs.setString('lang', code);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboarded = true;
    await _prefs.setBool('onboarded', true);
    notifyListeners();
  }

  // ---------- إعدادات الصلاة ----------
  String prayerMethod = ''; // فارغ = اقتراح تلقائي حسب الموقع
  bool asrHanafi = false;
  bool autoAdhan = false;

  Future<void> setPrayerMethod(String id) async {
    prayerMethod = id;
    notifyListeners();
    await _prefs.setString('prayerMethod', id);
  }

  Future<void> setAsrHanafi(bool v) async {
    asrHanafi = v;
    notifyListeners();
    await _prefs.setBool('asrHanafi', v);
  }

  Future<void> setAutoAdhan(bool v) async {
    autoAdhan = v;
    notifyListeners();
    await _prefs.setBool('autoAdhan', v);
  }

  // ---------- الحساب والإعدادات ----------
  String userName = '';
  double fontScale = 1.0;
  Set<String> favorites = {};

  bool isFav(String id) => favorites.contains(id);

  Future<void> setUserName(String v) async {
    userName = v.trim();
    notifyListeners();
    await _prefs.setString('userName', userName);
  }

  Future<void> setFontScale(double v, {bool save = true}) async {
    fontScale = v.clamp(0.85, 1.4);
    notifyListeners();
    if (save) await _prefs.setDouble('fontScale', fontScale);
  }

  /// يعيد true إذا أُضيف الدعاء إلى المحفوظات، وfalse إذا أُزيل
  Future<bool> toggleFavorite(String id) async {
    final added = favorites.add(id);
    if (!added) favorites.remove(id);
    notifyListeners();
    await _prefs.setStringList('favs', favorites.toList());
    return added;
  }

  Future<void> resetAllProgress() async {
    tawafRounds = 0;
    saiTrips = 0;
    _saiBase = 0;
    _saiStartMs = 0;
    notifyListeners();
    await _prefs.setInt('tawafRounds', 0);
    await _saveSai();
  }

  // ---------- السعي ----------
  int saiTrips = 0; // الرحلات المكتملة من 0 إلى 7
  int _saiBase = 0; // ثوانٍ محسوبة قبل آخر تشغيل
  int _saiStartMs = 0; // وقت بدء التشغيل الحالي (0 = متوقف)

  bool get saiRunning => _saiStartMs != 0;
  bool get saiStarted => saiTrips > 0 || _saiBase > 0 || saiRunning;
  int get saiElapsed =>
      _saiBase +
      (saiRunning
          ? (DateTime.now().millisecondsSinceEpoch - _saiStartMs) ~/ 1000
          : 0);

  Future<void> _saveSai() async {
    await _prefs.setInt('saiTrips', saiTrips);
    await _prefs.setInt('saiBase', _saiBase);
    await _prefs.setInt('saiStartMs', _saiStartMs);
  }

  Future<void> startSai() async {
    if (saiRunning) return;
    _saiStartMs = DateTime.now().millisecondsSinceEpoch;
    notifyListeners();
    await _saveSai();
  }

  Future<void> toggleSaiPause() async {
    if (saiRunning) {
      _saiBase = saiElapsed;
      _saiStartMs = 0;
    } else {
      _saiStartMs = DateTime.now().millisecondsSinceEpoch;
    }
    notifyListeners();
    await _saveSai();
  }

  Future<void> completeSaiTrip() async {
    if (saiTrips >= kSaiTotal) return;
    saiTrips++;
    if (saiTrips >= kSaiTotal) {
      _saiBase = saiElapsed; // نوقف المؤقت عند إتمام السعي
      _saiStartMs = 0;
    }
    notifyListeners();
    await _saveSai();
  }

  Future<void> undoSaiTrip() async {
    if (saiTrips <= 0) return;
    saiTrips--;
    notifyListeners();
    await _saveSai();
  }

  Future<void> resetSai() async {
    saiTrips = 0;
    _saiBase = 0;
    _saiStartMs = 0;
    notifyListeners();
    await _saveSai();
  }

  // ---------- الطواف ----------
  Future<void> completeTawafLap() async {
    if (tawafRounds >= kTawafTotal) return;
    tawafRounds++;
    notifyListeners();
    await _prefs.setInt('tawafRounds', tawafRounds);
  }

  Future<void> undoTawafLap() async {
    if (tawafRounds <= 0) return;
    tawafRounds--;
    notifyListeners();
    await _prefs.setInt('tawafRounds', tawafRounds);
  }

  Future<void> resetTawaf() async {
    tawafRounds = 0;
    notifyListeners();
    await _prefs.setInt('tawafRounds', 0);
  }
}
