import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_smart_guide/features/voice/voice_command.dart';

void main() {
  const cases = <String, VoiceIntent>{
    'كم باقي لي شوط': VoiceIntent.remaining,
    'كم أنجزت': VoiceIntent.remaining,
    'كم شوط خلصت': VoiceIntent.remaining,
    'هل بقي لي شوط': VoiceIntent.remaining,
    'الشوط التالي': VoiceIntent.completeLap,
    'أنهيت الشوط': VoiceIntent.completeLap,
    'لم أنهِ الشوط': VoiceIntent.unknown,
    'ما خلصت الشوط': VoiceIntent.notCompleted,
    'اقرأ دعاء الشوط الثالث': VoiceIntent.readDua,
    'اقرأ دعاء الشوط التالي': VoiceIntent.readDua,
    'افتح الدعاء': VoiceIntent.openDuas,
    'افتح الدليل': VoiceIntent.openGuide,
    'افتح القبلة': VoiceIntent.openQibla,
    'افتح أوقات الصلاة': VoiceIntent.openPrayer,
    'القبلة': VoiceIntent.openQibla,
    'متى المغرب': VoiceIntent.prayerTime,
    'كم باقي على العصر': VoiceIntent.prayerLeft,
    'كم باقي للمغرب': VoiceIntent.prayerLeft,
    'هل يجوز أن أقطع الشوط': VoiceIntent.fatwa,
    'ما حكم من نسي شوطا': VoiceIntent.fatwa,
    'هل أنهيت الشوط': VoiceIntent.fatwa,
    'المسجد الحرام': VoiceIntent.unknown,
    'السلام عليكم': VoiceIntent.unknown,
    '': VoiceIntent.unknown,
  };

  cases.forEach((text, intent) {
    test('"$text" => ${intent.name}', () {
      expect(parseVoiceCommand(text).intent, intent);
    });
  });

  test('lap and prayer are extracted', () {
    expect(parseVoiceCommand('اقرأ دعاء الشوط الثالث').lap, 3);
    expect(parseVoiceCommand('كم باقي على العصر').prayer, 'asr');
  });
}
