// جسر الصوت: يستخدم Web Speech API المدمجة في المتصفح (بدون مفاتيح ولا خدمات خارجية يضيفها التطبيق).
// يستدعيه lib/features/voice/speech_bridge_web.dart
(function () {
  'use strict';
  var SILENCE_MS = 8000;      // يتوقف الاستماع بعد 8 ثوانٍ صمت
  var NO_AUDIO_MS = 30000;    // أمان: إن لم يبدأ الالتقاط (نافذة الإذن مفتوحة مثلًا)
  var current = null;

  function Recognition() {
    return window.SpeechRecognition || window.webkitSpeechRecognition;
  }

  function close(s) {
    s.closed = true;
    clearTimeout(s.timer);
    if (current === s) current = null;
    try { s.rec.abort(); } catch (e) {}
  }

  // يُستدعى مرة واحدة فقط لكل جلسة استماع
  function finish(s, status, text) {
    if (s.closed) return;
    close(s);
    s.onDone(status, text || '');
  }

  function arm(s, ms) {
    clearTimeout(s.timer);
    s.timer = setTimeout(function () {
      finish(s, s.text ? 'result' : 'silence', s.text);
    }, ms);
  }

  function stop() {
    if (current) close(current);
  }

  function listen(onPartial, onDone) {
    stop();
    var R = Recognition();
    if (!R) { onDone('unsupported', ''); return; }
    var rec = new R();
    var s = { rec: rec, closed: false, text: '', timer: 0, deadline: 0, onDone: onDone };
    current = s;
    rec.lang = 'ar-SA';
    rec.continuous = true;
    rec.interimResults = true;
    rec.maxAlternatives = 1;

    rec.onaudiostart = function () {
      if (s.closed || s.deadline) return;
      s.deadline = Date.now() + SILENCE_MS;
      arm(s, SILENCE_MS);
    };
    rec.onresult = function (e) {
      if (s.closed) return;
      var text = '', isFinal = false;
      for (var i = e.resultIndex; i < e.results.length; i++) {
        text += e.results[i][0].transcript;
        if (e.results[i].isFinal) isFinal = true;
      }
      text = text.trim();
      if (!text) return;
      s.text = text;
      // أول نتيجة نهائية = أمر واحد، ثم نتوقف
      if (isFinal) { finish(s, 'result', text); return; }
      s.deadline = Date.now() + SILENCE_MS;
      arm(s, SILENCE_MS);
      onPartial(text);
    };
    rec.onerror = function (e) {
      if (s.closed) return;
      if (e.error === 'not-allowed' || e.error === 'service-not-allowed') finish(s, 'denied');
      else if (e.error === 'audio-capture') finish(s, 'nomic');
      else if (e.error === 'network') finish(s, 'network');
      else if (e.error !== 'no-speech' && e.error !== 'aborted') finish(s, 'error');
    };
    rec.onend = function () {
      if (s.closed) return;
      if (s.text) { finish(s, 'result', s.text); return; }
      // بعض المتصفحات تُنهي مبكرًا: نعيد التشغيل حتى تكتمل مهلة الصمت
      if (s.deadline && Date.now() < s.deadline - 500) {
        try { rec.start(); return; } catch (err) {}
      }
      finish(s, 'silence');
    };

    arm(s, NO_AUDIO_MS);
    try { rec.start(); } catch (e) { finish(s, 'error'); }
  }

  function arabicVoice() {
    var list = window.speechSynthesis.getVoices() || [];
    var found = null;
    for (var i = 0; i < list.length; i++) {
      var lang = (list[i].lang || '').toLowerCase().replace('_', '-');
      if (lang === 'ar-sa') return { voice: list[i], total: list.length };
      if (!found && lang.indexOf('ar') === 0) found = list[i];
    }
    return { voice: found, total: list.length };
  }

  // يرجع false إذا تأكد أن الجهاز لا يملك صوتًا عربيًا أو لا يدعم النطق
  function speak(text) {
    if (!window.speechSynthesis || !window.SpeechSynthesisUtterance) return false;
    var synth = window.speechSynthesis;
    synth.cancel();
    var v = arabicVoice();
    if (!v.voice && v.total > 0) return false;
    var u = new SpeechSynthesisUtterance(text);
    u.lang = v.voice ? v.voice.lang : 'ar-SA';
    if (v.voice) u.voice = v.voice;
    u.rate = 0.95;
    synth.speak(u);
    return true;
  }

  function stopSpeaking() {
    if (window.speechSynthesis) window.speechSynthesis.cancel();
  }

  // iOS لا ينطق إلا إذا بدأ النطق من لمسة المستخدم
  function prime() {
    if (!window.speechSynthesis || !window.SpeechSynthesisUtterance) return;
    var u = new SpeechSynthesisUtterance(' ');
    u.volume = 0;
    window.speechSynthesis.speak(u);
    window.speechSynthesis.getVoices();
  }

  window.umrahVoice = {
    supported: function () { return !!Recognition(); },
    listen: listen,
    stop: stop,
    speak: speak,
    stopSpeaking: stopSpeaking,
    prime: prime
  };
  if (window.speechSynthesis) window.speechSynthesis.getVoices();
})();
