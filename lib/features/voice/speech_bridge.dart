/// الصوت متاح على الويب فقط (المشروع ويب). على غيره نستخدم النسخة الفارغة فلا ينكسر البناء.
export 'speech_bridge_stub.dart' if (dart.library.js_interop) 'speech_bridge_web.dart';
