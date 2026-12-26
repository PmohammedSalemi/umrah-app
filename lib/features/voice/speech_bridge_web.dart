import 'dart:js_interop';

// الدوال معرّفة في web/voice.js
@JS('umrahVoice')
external JSObject? get _voice;

@JS('umrahVoice.supported')
external bool _supported();

@JS('umrahVoice.listen')
external void _listen(JSFunction onPartial, JSFunction onDone);

@JS('umrahVoice.stop')
external void _stop();

@JS('umrahVoice.speak')
external bool _speak(String text);

@JS('umrahVoice.stopSpeaking')
external void _stopSpeaking();

@JS('umrahVoice.prime')
external void _prime();

class SpeechBridge {
  static bool get supported => _voice != null && _supported();

  static void listen({
    required void Function(String text) onPartial,
    required void Function(String status, String text) onDone,
  }) {
    if (_voice == null) {
      onDone('unsupported', '');
      return;
    }
    _listen(
      ((JSString text) => onPartial(text.toDart)).toJS,
      ((JSString status, JSString text) => onDone(status.toDart, text.toDart)).toJS,
    );
  }

  static void stop() {
    if (_voice != null) _stop();
  }

  static bool speak(String text) => _voice != null && _speak(text);

  static void stopSpeaking() {
    if (_voice != null) _stopSpeaking();
  }

  static void prime() {
    if (_voice != null) _prime();
  }
}
