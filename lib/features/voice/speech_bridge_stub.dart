class SpeechBridge {
  static bool get supported => false;
  static void listen({
    required void Function(String text) onPartial,
    required void Function(String status, String text) onDone,
  }) =>
      onDone('unsupported', '');
  static void stop() {}
  static bool speak(String text) => false;
  static void stopSpeaking() {}
  static void prime() {}
}
