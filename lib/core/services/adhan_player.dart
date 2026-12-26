import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// تشغيل الأذان من ملفات الصوت داخل assets/audio
class AdhanPlayer {
  static const makkahFile = 'assets/audio/adhan_makkah.mp3';
  static const fajrFile = 'assets/audio/adhan_fajr.mp3';

  static final ValueNotifier<bool> playing = ValueNotifier(false);
  static AudioPlayer? _p;
  static Set<String>? _assets;

  static void _ensure() {
    if (_p != null) return;
    final p = AudioPlayer();
    p.onPlayerStateChanged.listen((s) => playing.value = s == PlayerState.playing);
    p.onPlayerComplete.listen((_) => playing.value = false);
    _p = p;
  }

  static Future<bool> _has(String file) async {
    try {
      _assets ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
      return _assets!.contains(file);
    } catch (_) {
      return false;
    }
  }

  /// هل يوجد ملف أذان داخل التطبيق؟
  static Future<bool> available() async => await _has(makkahFile);

  /// يرجع false إذا لم يوجد ملف الصوت أو تعذّر التشغيل
  static Future<bool> play({bool fajr = false}) async {
    var file = fajr ? fajrFile : makkahFile;
    if (!await _has(file)) file = makkahFile;
    if (!await _has(file)) return false;
    try {
      _ensure();
      await _p!.stop();
      await _p!.play(AssetSource(file.replaceFirst('assets/', '')));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stop() async {
    try {
      await _p?.stop();
    } catch (_) {}
    playing.value = false;
  }
}
