/// اللغات العشرون الأكثر استخدامًا بين الحجاج والمعتمرين في الحرم
class AppLanguage {
  final String code;
  final String native;
  final String english;
  final bool rtl;
  const AppLanguage(this.code, this.native, this.english, {this.rtl = false});
}

const appLanguages = <AppLanguage>[
  AppLanguage('ar', 'العربية', 'Arabic', rtl: true),
  AppLanguage('en', 'English', 'English'),
  AppLanguage('ur', 'اردو', 'Urdu', rtl: true),
  AppLanguage('id', 'Bahasa Indonesia', 'Indonesian'),
  AppLanguage('tr', 'Türkçe', 'Turkish'),
  AppLanguage('fa', 'فارسی', 'Persian', rtl: true),
  AppLanguage('bn', 'বাংলা', 'Bengali'),
  AppLanguage('ms', 'Bahasa Melayu', 'Malay'),
  AppLanguage('fr', 'Français', 'French'),
  AppLanguage('hi', 'हिन्दी', 'Hindi'),
  AppLanguage('ru', 'Русский', 'Russian'),
  AppLanguage('es', 'Español', 'Spanish'),
  AppLanguage('zh', '中文', 'Chinese'),
  AppLanguage('ha', 'Hausa', 'Hausa'),
  AppLanguage('sw', 'Kiswahili', 'Swahili'),
  AppLanguage('ps', 'پښتو', 'Pashto', rtl: true),
  AppLanguage('so', 'Soomaali', 'Somali'),
  AppLanguage('de', 'Deutsch', 'German'),
  AppLanguage('uz', 'Oʻzbekcha', 'Uzbek'),
  AppLanguage('am', 'አማርኛ', 'Amharic'),
];

final supportedLangs = [for (final l in appLanguages) l.code];

/// لغات لا تدعمها مكتبة Flutter الأساسية؛ نستخدم الإنجليزية لعناصر النظام فقط
const materialUnsupported = {'ha', 'so'};

AppLanguage languageByCode(String code) =>
    appLanguages.firstWhere((l) => l.code == code, orElse: () => appLanguages[1]);
