class TawafDua {
  final String arabic;
  final String meaningEn;
  final String refAr;
  final String refEn;
  const TawafDua(this.arabic, this.meaningEn, this.refAr, this.refEn);
}

const tawafDuas = <TawafDua>[
  TawafDua(
    'بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ',
    'In the name of Allah, and Allah is the Greatest.',
    'عند الحجر الأسود',
    'At the Black Stone',
  ),
  TawafDua(
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
    'البقرة: 201',
    'Al-Baqarah 2:201',
  ),
  TawafDua(
    'رَبَّنَا تَقَبَّلْ مِنَّا إِنَّكَ أَنتَ السَّمِيعُ الْعَلِيمُ',
    'Our Lord, accept this from us. You are the All-Hearing, the All-Knowing.',
    'البقرة: 127',
    'Al-Baqarah 2:127',
  ),
  TawafDua(
    'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
    'Glory be to Allah, all praise is due to Allah, there is no god but Allah, and Allah is the Greatest.',
    'ذكر',
    'Dhikr',
  ),
  TawafDua(
    'رَبِّ اغْفِرْ وَارْحَمْ وَأَنتَ خَيْرُ الرَّاحِمِينَ',
    'My Lord, forgive and have mercy, for You are the best of those who show mercy.',
    'المؤمنون: 118',
    'Al-Mu\'minun 23:118',
  ),
  TawafDua(
    'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
    'Our Lord, we have wronged ourselves. If You do not forgive us and have mercy on us, we will surely be among the losers.',
    'الأعراف: 23',
    'Al-A\'raf 7:23',
  ),
  TawafDua(
    'رَبَّنَا لَا تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً إِنَّكَ أَنتَ الْوَهَّابُ',
    'Our Lord, do not let our hearts deviate after You have guided us, and grant us mercy from Yourself. You are the Bestower.',
    'آل عمران: 8',
    'Aal-Imran 3:8',
  ),
];
