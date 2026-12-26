/// فهم الأوامر الصوتية العربية. منطق خالص بدون Flutter ليسهل اختباره.
enum VoiceIntent {
  remaining,
  completeLap,
  notCompleted,
  readDua,
  openDuas,
  openGuide,
  openQibla,
  openPrayer,
  prayerTime,
  prayerLeft,
  fatwa,
  unknown,
}

class VoiceCommand {
  final VoiceIntent intent;

  /// رقم الشوط إن ذُكر (1 إلى 7)
  final int? lap;

  /// مفتاح الصلاة: fajr, sunrise, dhuhr, asr, maghrib, isha (null = الصلاة القادمة)
  final String? prayer;

  /// 'tawaf' أو 'sai' إن ذُكر صراحة
  final String? ritual;

  const VoiceCommand(this.intent, {this.lap, this.prayer, this.ritual});
}

/// توحيد الكتابة: إزالة التشكيل وتوحيد الهمزات والتاء المربوطة والأرقام
String normalizeArabic(String s) {
  var out = s.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '');
  const map = {
    'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ى': 'ي', 'ة': 'ه', 'ؤ': 'و', 'ئ': 'ي',
  };
  map.forEach((k, v) => out = out.replaceAll(k, v));
  const digits = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < digits.length; i++) {
    out = out.replaceAll(digits[i], '$i');
  }
  out = out.replaceAll(RegExp(r'[^\u0621-\u064A0-9 ]'), ' ');
  return out.replaceAll(RegExp(r' +'), ' ').trim();
}

// كل الكلمات هنا مكتوبة بعد التوحيد
const _strongFatwa = {
  'حكم', 'يجوز', 'جايز', 'يصح', 'يبطل', 'بطل', 'فديه', 'كفاره', 'حلال', 'حرام',
  'يجب', 'واجب', 'ينفع', 'فتوي', 'افتني', 'شككت', 'نسيت', 'وضوء', 'الوضوء', 'وضويي',
  'انتقض', 'حايض', 'الحيض', 'محظورات',
};
const _openVerbs = {
  'افتح', 'فتح', 'تفتح', 'اعرض', 'وريني', 'ارني', 'اذهب', 'روح', 'خذني', 'ودني',
};
const _readVerbs = {'اقرا', 'اقري', 'قل', 'سمعني', 'اسمعني', 'ردد', 'اتل'};
const _duaWords = {'دعاء', 'الدعاء', 'ادعيه', 'الادعيه'};
const _guideWords = {'دليل', 'الدليل', 'المناسك'};
const _qiblaWords = {'قبله', 'القبله', 'البوصله'};
const _prayerListWords = {'اوقات', 'مواقيت', 'الصلاه', 'صلاه'};
const _prayers = {
  'الفجر': 'fajr', 'فجر': 'fajr',
  'الشروق': 'sunrise', 'شروق': 'sunrise',
  'الظهر': 'dhuhr', 'ظهر': 'dhuhr',
  'العصر': 'asr', 'عصر': 'asr', 'عالعصر': 'asr',
  'المغرب': 'maghrib', 'مغرب': 'maghrib', 'عالمغرب': 'maghrib',
  'العشاء': 'isha', 'عشاء': 'isha', 'العشا': 'isha',
};
const _leftWords = {'باقي', 'الباقي', 'بقي', 'تبقي', 'يتبقي', 'متبقي', 'المتبقي'};
const _countWords = {
  'انجزت', 'خلصت', 'اكملت', 'سويت', 'طفت', 'سعيت', 'مشيت', 'شوط', 'شوطا', 'اشواط',
  'الاشواط', 'وصلت',
};
const _doneVerbs = {
  'انهيت', 'خلصت', 'اكملت', 'كملت', 'تممت', 'اتممت', 'انتهيت', 'خلص', 'انتهي',
};
const _negations = {'ما', 'لم', 'لا', 'مو', 'مش', 'ليس', 'لسه', 'لسا', 'ماني'};
const _lapWords = {
  'الاول': 1, 'اول': 1, '1': 1,
  'الثاني': 2, 'التاني': 2, 'ثاني': 2, '2': 2,
  'الثالث': 3, 'التالت': 3, 'ثالث': 3, '3': 3,
  'الرابع': 4, 'رابع': 4, '4': 4,
  'الخامس': 5, 'خامس': 5, '5': 5,
  'السادس': 6, 'سادس': 6, '6': 6,
  'السابع': 7, 'سابع': 7, '7': 7,
};

/// صيغ الكلمة المحتملة: كما هي، وبدون واو/فاء العطف، و"للمغرب" = "المغرب"
Iterable<String> _forms(String t) sync* {
  yield t;
  if (t.length > 3 && (t.startsWith('و') || t.startsWith('ف'))) yield t.substring(1);
  if (t.length > 3 && t.startsWith('لل')) yield 'ال${t.substring(2)}';
}

VoiceCommand parseVoiceCommand(String raw) {
  final tokens = normalizeArabic(raw).split(' ').where((t) => t.isNotEmpty).toList();
  bool has(Set<String> words) => tokens.any((t) => _forms(t).any(words.contains));

  int? lap;
  String? prayer;
  for (final t in tokens) {
    for (final f in _forms(t)) {
      lap ??= _lapWords[f];
      prayer ??= _prayers[f];
    }
  }
  final ritual = has({'السعي', 'سعي', 'سعيت'})
      ? 'sai'
      : (has({'الطواف', 'طواف', 'طفت'}) ? 'tawaf' : null);

  VoiceCommand cmd(VoiceIntent i) =>
      VoiceCommand(i, lap: lap, prayer: prayer, ritual: ritual);

  if (tokens.isEmpty) return cmd(VoiceIntent.unknown);

  // 1) الأسئلة الفقهية أولًا: لا نفتي ولا نغيّر العدّاد
  if (has(_strongFatwa) || (has({'ماذا', 'ايش', 'وش'}) && has({'افعل', 'اسوي', 'علي'}))) {
    return cmd(VoiceIntent.fatwa);
  }

  VoiceCommand? target() {
    if (has(_qiblaWords)) return cmd(VoiceIntent.openQibla);
    if (has(_guideWords)) return cmd(VoiceIntent.openGuide);
    if (has(_duaWords)) return cmd(VoiceIntent.openDuas);
    if (has(_prayerListWords)) return cmd(VoiceIntent.openPrayer);
    return null;
  }

  // 2) التنقل
  if (has(_openVerbs)) {
    final t = target();
    if (t != null) return t;
  }

  // 3) قراءة الدعاء
  if (has(_duaWords) && (has(_readVerbs) || has({'الشوط', 'شوط'}))) {
    return cmd(VoiceIntent.readDua);
  }
  if (has(_readVerbs) && lap != null) return cmd(VoiceIntent.readDua);

  // 4) أوقات الصلاة
  final asksPrayer = prayer != null || has({'الصلاه', 'صلاه'});
  if (asksPrayer && (has(_leftWords) || has({'كم'}))) return cmd(VoiceIntent.prayerLeft);
  if (asksPrayer && (has({'متي', 'وقت', 'اذان', 'الاذان', 'ساعه'}))) {
    return cmd(VoiceIntent.prayerTime);
  }

  // 5) كم باقي / كم أنجزت
  if (has({'كم'}) && (has(_leftWords) || has(_countWords))) return cmd(VoiceIntent.remaining);

  // 6) تسجيل شوط: أمر قصير وصريح فقط
  final next = has({'الشوط', 'شوط'}) && has({'التالي', 'الجاي', 'التاليه'});
  final finished = has(_doneVerbs) && has({'الشوط', 'شوط', 'شوطا'});
  if ((next || finished) && tokens.length <= 6 && !has({'هل', 'متي', 'كيف'})) {
    return cmd(has(_negations) ? VoiceIntent.notCompleted : VoiceIntent.completeLap);
  }

  if (has({'هل'}) && has(_leftWords)) return cmd(VoiceIntent.remaining);
  if (has({'هل', 'كيف'})) return cmd(VoiceIntent.fatwa);

  // 7) اسم الصفحة وحده: "القبلة"، "أوقات الصلاة"
  if (tokens.length <= 3) {
    final t = target();
    if (t != null) return t;
  }
  return cmd(VoiceIntent.unknown);
}
