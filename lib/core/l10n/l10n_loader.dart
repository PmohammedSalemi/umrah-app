import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// ترتيب الأسطر في ملفات assets/i18n/<code>.txt (سطر واحد لكل مفتاح)
const kExtraKeys = <String>[
  'greeting', 'demoName', 'demoLocation', 'umrahJourney', 'yourSacredJourney',
  'journeySub', 'continueUmrah', 'dayOf', 'umrahProgress', 'ritualsCompleted',
  'percentComplete', 'completed', 'nextRitual', 'rounds', 'laps',
  'makkah', 'ritualsGuidance', 'viewAll', 'startTawaf', 'circumambulation',
  'startSai', 'betweenSafaMarwa', 'begin', 'dua', 'supplications',
  'guide', 'stepByStep', 'dailyDua', 'dailyDuaMeaning', 'tawafSub',
  'masjidHaram', 'roundOf', 'ofTotal', 'roundsCompleted', 'roundsTotal',
  'completeLap', 'tapAfter', 'duaForLap', 'undo', 'reset',
  'resetConfirm', 'cancel', 'confirmReset', 'tawafDone', 'tawafDoneSub',
  'goSai', 'duaNote', 'ihram', 'ihramSub', 'ihLocTitle',
  'ihLocHint', 'ihLocate', 'ihLocating', 'ihAccuracy', 'ihDistKaaba',
  'ihNearest', 'ihChoose', 'ihDistMiqat', 'ihAtMiqat', 'ihNearMiqat',
  'ihFarMiqat', 'ihNearMakkah', 'ihErrOff', 'ihErrDenied', 'ihErrForever',
  'ihErr', 'ihFlightNote', 'ihSunnahTitle', 'ihProhibTitle', 'ihDuasTitle',
  'ihDisclaimer', 'atTitle', 'atHint', 'atEnable', 'atSim',
  'atStop', 'atStartMark', 'atStartHint', 'atRemark', 'atLapProgress',
  'atRemaining', 'atDistKaaba', 'atDirection', 'atWeak', 'atOut',
  'atSimOn', 'atNote', 'atWaiting', 'locBtn', 'fpLocHint',
];

/// ترتيب الأسطر في ملفات assets/i18n/s_<code>.txt (نصوص شاشة السعي)
const kSaiKeys = <String>[
  'saiSub', 'tripProgress', 'tripsOf', 'currentTrip', 'towardsMarwa',
  'towardsSafa', 'fromTo', 'safa', 'marwa', 'destination',
  'distThisTrip', 'timeElapsed', 'totalOverall', 'saiNextHint', 'saiStart',
  'saiStartSub', 'completeTrip', 'saiTapReach', 'finishSai', 'pause',
  'resume', 'share', 'saiDone', 'saiDoneSub', 'saiGreen',
  'saiDuaStart', 'saiDuaTop', 'saiDuaWalk', 'saiMeanStart', 'saiMeanTop',
  'saiMeanWalk', 'saiShareText', 'saiCopied', 'saiNote',
];

/// ترتيب الأسطر في ملفات assets/i18n/d_<code>.txt (الأدعية والحساب)
const kDuaKeys = <String>[
  'duasTitle', 'duasSub', 'catAll', 'catFav', 'noFav',
  'copy', 'duaSaved', 'duaUnsaved', 'featAuthentic', 'featOffline',
  'yourName', 'editName', 'nameHint', 'save', 'yourProgress',
  'tawafProgress', 'saiProgress', 'settings', 'language', 'textSize',
  'resetAll', 'resetAllConfirm', 'resetDone', 'about', 'aboutApp',
  'version', 'privacyNote', 'aboutDisclaimer', 'mTawaf1', 'mTawaf3',
  'mTawaf4', 'mTawaf6', 'mTawaf7',
];

/// ترتيب الأسطر في ملفات assets/i18n/p_<code>.txt (الرئيسية والقبلة والصلاة)
const kPrayKeys = <String>[
  'hubTitle', 'hubSub', 'hubUmrah', 'hubUmrahSub', 'hubQibla',
  'hubQiblaSub', 'hubPrayer', 'hubPrayerSub', 'updateLoc', 'needLoc',
  'locSaved', 'compassTitle', 'qiblaBearing', 'kaabaDistance', 'yourHeading',
  'qiblaAligned', 'turnToQibla', 'calibrate', 'noSensor', 'testMode',
  'compassNote', 'prayerTitle', 'nextPrayer', 'timeLeft', 'fajr',
  'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha',
  'method', 'mMakkah', 'mMWL', 'mEgypt', 'mKarachi',
  'mISNA', 'asrSchool', 'asrStd', 'asrHanafi', 'autoAdhan',
  'playAdhan', 'stopAdhan', 'adhanMissing', 'prayerNote',
];

/// يحمّل نصوص اللغة الحالية من ملفات الأصول (الملفات الأربعة تُحمَّل بالتوازي لسرعة الإقلاع)
class L10n {
  static String _code = '';
  static Map<String, String> _m = {};
  static String _gCode = '';
  static List<String> _g = [];

  static String? get(String code, String key) => code == _code ? _m[key] : null;

  /// نصوص دليل الإحرام: 10 سنن، 8 محظورات، 5 عناوين أدعية، 5 معانٍ
  static String? guide(String code, int i) =>
      (code == _gCode && i >= 0 && i < _g.length) ? _g[i] : null;

  static Future<List<String>?> _read(String path) async {
    try {
      final raw = await rootBundle.loadString(path);
      return raw
          .split('\n')
          .map((l) => l.replaceAll('\r', '').trim())
          .where((l) => l.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('i18n load failed: $path ($e)');
      return null;
    }
  }

  static Future<void> load(String code) async {
    final r = await Future.wait([
      _read('assets/i18n/$code.txt'),
      _read('assets/i18n/s_$code.txt'),
      _read('assets/i18n/d_$code.txt'),
      _read('assets/i18n/g_$code.txt'),
      _read('assets/i18n/p_$code.txt'),
    ]);

    final map = <String, String>{};
    void merge(List<String>? lines, List<String> keys, String name) {
      if (lines == null) return;
      if (lines.length != keys.length) {
        debugPrint('i18n/$name$code.txt: expected ${keys.length} lines, found ${lines.length}');
        return;
      }
      for (var i = 0; i < keys.length; i++) {
        map[keys[i]] = lines[i];
      }
    }

    merge(r[0], kExtraKeys, '');
    merge(r[1], kSaiKeys, 's_');
    merge(r[2], kDuaKeys, 'd_');
    merge(r[4], kPrayKeys, 'p_');

    _m = map;
    _code = map.isEmpty ? '' : code;

    final g = r[3];
    if (g != null && g.length == 28) {
      _g = g;
      _gCode = code;
    } else {
      _g = [];
      _gCode = '';
    }
  }
}
