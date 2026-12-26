class Miqat {
  final String id, nameAr, nameEn, noteAr, noteEn;
  final double lat, lng;
  const Miqat(this.id, this.nameAr, this.nameEn, this.lat, this.lng, this.noteAr, this.noteEn);
}

/// إحداثيات تقريبية للإرشاد فقط
const miqats = <Miqat>[
  Miqat('hulayfah', 'ذو الحليفة (أبيار علي)', 'Dhul Hulayfah (Abyar Ali)', 24.4139, 39.5444,
      'لأهل المدينة ومن مرّ بها', 'For those coming via Madinah'),
  Miqat('juhfah', 'الجحفة (رابغ)', 'Al-Juhfah (Rabigh)', 22.7055, 39.1469,
      'لأهل الشام ومصر والمغرب ومن مرّ بها', 'For those coming from Sham, Egypt, Morocco'),
  Miqat('qarn', 'قرن المنازل (السيل الكبير)', 'Qarn al-Manazil (As-Sayl al-Kabir)', 21.6331, 40.4269,
      'لأهل نجد والطائف والرياض ومن مرّ بها', 'For those coming from Najd, Taif and Riyadh'),
  Miqat('yalamlam', 'يلملم (السعدية)', 'Yalamlam (As-Sa\'diyah)', 20.5172, 39.8712,
      'لأهل اليمن ومن مرّ بها', 'For those coming from Yemen'),
  Miqat('dhatirq', 'ذات عرق', 'Dhat Irq', 21.9333, 40.4333,
      'لأهل العراق ومن مرّ بها', 'For those coming from Iraq'),
];

class SunnahStep {
  final String ar, en;
  const SunnahStep(this.ar, this.en);
}

const sunnahSteps = <SunnahStep>[
  SunnahStep('الاغتسال للإحرام (غسل الإحرام).', 'Perform ghusl (full bath) for Ihram.'),
  SunnahStep('تقليم الأظافر وإزالة الشعر الزائد قبل الإحرام، لا بعده.',
      'Trim nails and remove unwanted hair before Ihram, not after.'),
  SunnahStep('التطيّب في البدن لا في ثوب الإحرام، قبل عقد النية.',
      'Apply perfume to the body (not the Ihram garments) before the intention.'),
  SunnahStep('للرجل: لبس إزار ورداء أبيضين نظيفين.',
      'Men: wear two clean white sheets (izar and rida).'),
  SunnahStep('للمرأة: لباس ساتر عادي بلا زينة ظاهرة.',
      'Women: modest everyday clothing without showy adornment.'),
  SunnahStep('الإحرام بعد صلاة فريضة إن وافق وقتها، أو بعد صلاة ركعتين إن تيسّر.',
      'Enter Ihram after an obligatory prayer if the time fits, or after two rak\'ahs if possible.'),
  SunnahStep('عقد النية: «لبّيك اللهم عمرة»، ثم التلبية.',
      'Make the intention: "Labbayk Allahumma \'Umrah", then the Talbiyah.'),
  SunnahStep('الإكثار من التلبية والتكبير والتهليل حتى تبدأ الطواف.',
      'Repeat the Talbiyah, takbir and tahlil often until you begin Tawaf.'),
  SunnahStep('الرجال يرفعون صوتهم بالتلبية، والنساء يُسمِعن أنفسهن.',
      'Men raise their voices in the Talbiyah; women say it quietly.'),
  SunnahStep('دخول المسجد الحرام بالرجل اليمنى مع الدعاء.',
      'Enter Masjid al-Haram with the right foot and the dua.'),
];

class IhramRule {
  final String ar, en;
  const IhramRule(this.ar, this.en);
}

const ihramRules = <IhramRule>[
  IhramRule('أخذ الشعر أو الأظافر.', 'Cutting hair or nails.'),
  IhramRule('استعمال الطيب في البدن أو الثوب.', 'Using perfume on body or clothes.'),
  IhramRule('تغطية الرأس للرجل.', 'Covering the head (men).'),
  IhramRule('لبس المخيط للرجل.', 'Wearing sewn clothing (men).'),
  IhramRule('النقاب والقفازان للمرأة.', 'Face veil (niqab) and gloves (women).'),
  IhramRule('قتل الصيد أو التعرض له.', 'Hunting or harming game.'),
  IhramRule('عقد النكاح أو الخطبة.', 'Marriage contract or proposal.'),
  IhramRule('الجماع ومقدّماته.', 'Marital relations and what leads to it.'),
];

class IhramDua {
  final String titleAr, titleEn, arabic, meaningEn, ref;
  const IhramDua(this.titleAr, this.titleEn, this.arabic, this.meaningEn, this.ref);
}

const ihramDuas = <IhramDua>[
  IhramDua(
    'النية',
    'The intention',
    'لَبَّيْكَ اللَّهُمَّ عُمْرَةً',
    'Here I am, O Allah, for Umrah.',
    'مسلم',
  ),
  IhramDua(
    'التلبية',
    'The Talbiyah',
    'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
    'Here I am, O Allah, here I am. Here I am, You have no partner, here I am. Verily all praise and blessings are Yours, and all sovereignty. You have no partner.',
    'البخاري ومسلم',
  ),
  IhramDua(
    'دعاء السفر',
    'Travel dua',
    'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    'Allah is the Greatest (x3). Glory to Him who subjected this to us, and we could not have done it ourselves; and to our Lord we shall return.',
    'مسلم',
  ),
  IhramDua(
    'الاشتراط (لمن يخشى العائق)',
    'Conditional intention (if you fear being prevented)',
    'اللَّهُمَّ مَحِلِّي حَيْثُ حَبَسْتَنِي',
    'O Allah, my place of release is wherever You hold me back.',
    'البخاري ومسلم',
  ),
  IhramDua(
    'دخول المسجد الحرام',
    'Entering Masjid al-Haram',
    'بِسْمِ اللَّهِ، وَالصَّلَاةُ وَالسَّلَامُ عَلَى رَسُولِ اللَّهِ، اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    'In the name of Allah, and peace and blessings upon the Messenger of Allah. O Allah, open for me the doors of Your mercy.',
    'مسلم، ابن ماجه',
  ),
];
