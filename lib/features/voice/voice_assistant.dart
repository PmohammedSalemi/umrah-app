import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/prayer_calc.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../compass/compass_screen.dart';
import '../guide/guide_screen.dart';
import '../prayer/prayer_screen.dart';
import '../sai/sai_data.dart';
import '../tawaf/tawaf_data.dart';
import 'speech_bridge.dart';
import 'voice_command.dart';

const _notUnderstood = 'لم أفهم، جرّب أن تقول: كم باقي لي شوط';
const _fatwaReply = 'هذا سؤال فقهي، راجع مركز الفتوى في الحرم';
const _ordinals = ['الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس', 'السابع'];
const _prayerNames = {
  'fajr': 'الفجر',
  'sunrise': 'الشروق',
  'dhuhr': 'الظهر',
  'asr': 'العصر',
  'maghrib': 'المغرب',
  'isha': 'العشاء',
};

String _laps(int n) => switch (n) {
      1 => 'شوط واحد',
      2 => 'شوطان',
      _ => '$n أشواط',
    };

String _unit(int n, String one, String two, String few) => switch (n) {
      1 => one,
      2 => two,
      >= 3 && <= 10 => '$n $few',
      _ => '$n $one',
    };

String _duration(Duration d) {
  final total = (d.inSeconds / 60).ceil();
  final h = total ~/ 60, m = total % 60;
  return [
    if (h > 0) _unit(h, 'ساعة', 'ساعتان', 'ساعات'),
    if (m > 0 || h == 0) _unit(m, 'دقيقة', 'دقيقتان', 'دقائق'),
  ].join(' و');
}

String _time(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'صباحًا' : 'مساءً'}';
}

/// زر الميكروفون العائم مع بطاقة الرد
class VoiceAssistant extends StatefulWidget {
  /// تبويب AppShell الحالي
  final int tab;
  final ValueChanged<int> onTab;
  const VoiceAssistant({super.key, required this.tab, required this.onTab});

  @override
  State<VoiceAssistant> createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  Timer? _hide;
  bool _listening = false;
  bool _asking = false;
  String _heard = '';
  String _reply = '';
  bool _noVoice = false;
  String? _actionLabel;
  VoidCallback? _action;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  }

  @override
  void didUpdateWidget(VoiceAssistant old) {
    super.didUpdateWidget(old);
    // لا نترك الميكروفون يستمع في صفحة لا زر فيها
    if (widget.tab > 2 && _listening) {
      SpeechBridge.stop();
      _setListening(false);
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    _pulse.dispose();
    SpeechBridge.stop();
    SpeechBridge.stopSpeaking();
    super.dispose();
  }

  void _setListening(bool v) {
    _listening = v;
    if (v) {
      _pulse.repeat();
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  void _close() {
    _hide?.cancel();
    SpeechBridge.stopSpeaking();
    setState(() {
      _heard = '';
      _reply = '';
      _action = null;
      _actionLabel = null;
    });
  }

  /// رد صوتي + نص
  void _say(String text, {String? actionLabel, VoidCallback? action, bool keep = false}) {
    if (!mounted) return;
    _hide?.cancel();
    final spoken = SpeechBridge.speak(text);
    setState(() {
      _reply = text;
      _noVoice = !spoken;
      _actionLabel = actionLabel;
      _action = action;
    });
    if (action == null && !keep) {
      _hide = Timer(const Duration(seconds: 12), () {
        if (mounted && !_listening) {
          setState(() {
            _heard = '';
            _reply = '';
          });
        }
      });
    }
  }

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  /// عند التنقل: نعرض الرد في شريط يظهر فوق الصفحة الجديدة
  void _navigate(String text, VoidCallback go) {
    _close();
    SpeechBridge.speak(text);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(text, textDirection: TextDirection.rtl),
          duration: const Duration(seconds: 2)));
    go();
  }

  Future<bool> _explainOnce() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('voiceExplained') ?? false) return true;
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppColors.surface,
          icon: const Icon(Icons.mic_rounded, color: AppColors.gold, size: 36),
          title: const Text('المساعد الصوتي'),
          content: const SingleChildScrollView(
            child: Text(
              'نحتاج إذن الميكروفون لسماع أمرك، مثل: «كم باقي لي شوط».\n\n'
              'لا يستمع التطبيق إلا بعد ضغطك الزر، ويتوقف بعد الأمر أو بعد 8 ثوانٍ من الصمت، '
              'ولا يحفظ صوتك. تحويل الصوت إلى نص يقوم به المتصفح، وقد يُرسل الصوت إلى خوادمه.\n\n'
              'يمكنك الرفض، وسيعمل باقي التطبيق كالمعتاد.',
              style: TextStyle(height: 1.6),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('ليس الآن')),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('متابعة', style: TextStyle(color: AppColors.gold)),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return false;
    await prefs.setBool('voiceExplained', true);
    return true;
  }

  Future<void> _toggle() async {
    if (_asking) return;
    if (_listening) {
      SpeechBridge.stop();
      setState(() => _setListening(false));
      return;
    }
    HapticFeedback.mediumImpact();
    _close();
    if (!SpeechBridge.supported) {
      _say('متصفحك لا يدعم التعرّف على الصوت. جرّب Chrome أو Safari.');
      return;
    }
    SpeechBridge.prime();
    _asking = true;
    final ok = await _explainOnce();
    _asking = false;
    if (!ok || !mounted) return;
    setState(() => _setListening(true));
    SpeechBridge.listen(
      onPartial: (text) {
        if (mounted) setState(() => _heard = text);
      },
      onDone: (status, text) {
        if (!mounted) return;
        setState(() {
          _setListening(false);
          if (text.isNotEmpty) _heard = text;
        });
        switch (status) {
          case 'result':
            _run(text);
          case 'silence':
            _say('لم أسمع شيئًا. اضغط الميكروفون وحاول مرة أخرى.');
          case 'denied':
            _say('لم يُسمح باستخدام الميكروفون. يمكنك السماح به من إعدادات المتصفح، '
                'وباقي التطبيق يعمل كالمعتاد.');
          case 'nomic':
            _say('لم أجد ميكروفونًا في هذا الجهاز.');
          case 'network':
            _say('التعرّف على الصوت يحتاج اتصالًا بالإنترنت في هذا المتصفح.');
          case 'unsupported':
            _say('متصفحك لا يدعم التعرّف على الصوت. جرّب Chrome أو Safari.');
          default:
            _say('تعذّر تشغيل الاستماع. حاول مرة أخرى.');
        }
      },
    );
  }

  Future<void> _run(String text) async {
    final app = context.read<AppState>();
    final cmd = parseVoiceCommand(text);
    // أي منسك؟ ما ذُكر صراحة، ثم الصفحة الحالية، ثم المنسك التالي
    final sai = cmd.ritual != null
        ? cmd.ritual == 'sai'
        : widget.tab == 2 || (widget.tab != 1 && app.tawafRounds >= kTawafTotal);
    final done = sai ? app.saiTrips : app.tawafRounds;
    final total = sai ? kSaiTotal : kTawafTotal;
    final name = sai ? 'السعي' : 'الطواف';
    String status(int n) => n >= total
        ? 'أتممت الأشواط السبعة في $name. تقبّل الله.'
        : n == 0
            ? 'لم تسجّل أي شوط في $name بعد، وبقي ${_laps(total)}.'
            : 'في $name: أنجزت ${_laps(n)}، وبقي ${_laps(total - n)}.';

    switch (cmd.intent) {
      case VoiceIntent.remaining:
        _say(status(done));
      case VoiceIntent.completeLap:
        if (done >= total) {
          _say(status(done));
        } else if (cmd.lap != null && cmd.lap != done + 1) {
          // رقم لا يطابق العدّاد: لا نغيّر شيئًا
          _say('لم أغيّر العدّاد. ${status(done)}');
        } else {
          HapticFeedback.heavyImpact();
          if (sai) {
            if (!app.saiStarted) await app.startSai();
            await app.completeSaiTrip();
          } else {
            await app.completeTawafLap();
          }
          _say('تم تسجيل الشوط. ${status(done + 1)}');
        }
      case VoiceIntent.notCompleted:
        _say('حسنًا، لم أسجّل شيئًا. ${status(done)}');
      case VoiceIntent.readDua:
        if (sai) {
          _say('ليس لكل شوط في السعي دعاء مخصّص. هذا الذكر على الصفا والمروة: $saiDuaTopAr',
              keep: true);
        } else {
          final lap = cmd.lap ?? math.min(done + 1, total);
          _say('دعاء مقترح للشوط ${_ordinals[lap - 1]}: ${tawafDuas[lap - 1].arabic}',
              keep: true);
        }
      case VoiceIntent.openDuas:
        _navigate('فتحت الأدعية', () => widget.onTab(3));
      case VoiceIntent.openGuide:
        _navigate('فتحت دليل المناسك', () => _open(const GuideScreen()));
      case VoiceIntent.openQibla:
        _navigate('فتحت بوصلة القبلة', () => _open(const CompassScreen()));
      case VoiceIntent.openPrayer:
        _navigate('فتحت أوقات الصلاة', () => _open(const PrayerScreen()));
      case VoiceIntent.prayerTime:
      case VoiceIntent.prayerLeft:
        _prayer(app, cmd);
      case VoiceIntent.fatwa:
        _say(_fatwaReply, actionLabel: 'فتح الدليل', action: () {
          _close();
          _open(const GuideScreen());
        });
      case VoiceIntent.unknown:
        _say(_notUnderstood);
    }
  }

  /// من نفس حساب صفحة أوقات الصلاة وإعداداتها
  void _prayer(AppState app, VoiceCommand cmd) {
    if (!app.hasLocation) {
      _say('لا أعرف موقعك بعد. افتح أوقات الصلاة وحدّد موقعك.',
          actionLabel: 'أوقات الصلاة', action: () {
        _close();
        _open(const PrayerScreen());
      });
      return;
    }
    final method = methodById(app.prayerMethod.isEmpty
        ? suggestMethod(app.userLat!, app.userLng!)
        : app.prayerMethod);
    final now = DateTime.now();
    Map<String, DateTime> times(DateTime date) => PrayerCalc.compute(
          lat: app.userLat!,
          lng: app.userLng!,
          date: date,
          tz: now.timeZoneOffset.inMinutes / 60.0,
          method: method,
          hanafi: app.asrHanafi,
        );
    final today = times(now);
    var key = cmd.prayer;
    if (key == null) {
      for (final k in const ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha']) {
        if (today[k]!.isAfter(now)) {
          key = k;
          break;
        }
      }
      key ??= 'fajr';
    }
    var at = today[key]!;
    final passed = !at.isAfter(now);
    if (cmd.intent == VoiceIntent.prayerTime) {
      _say('${_prayerNames[key]} اليوم الساعة ${_time(at)}.');
      return;
    }
    if (passed) at = times(DateTime(now.year, now.month, now.day + 1))[key]!;
    _say('بقي على ${_prayerNames[key]}${passed ? ' غدًا' : ''}: '
        '${_duration(at.difference(now))}.');
  }

  Widget _bubble(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: math.min(size.width - 32, 340),
          maxHeight: size.height * 0.4,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold.withOpacity(0.6)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 16)],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _listening && _heard.isEmpty ? 'أستمع إليك…' : _heard,
                      style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      SpeechBridge.stop();
                      setState(() => _setListening(false));
                      _close();
                    },
                    icon: const Icon(Icons.close, size: 18, color: AppColors.gold),
                  ),
                ],
              ),
              if (_reply.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Text(_reply,
                      style: const TextStyle(
                          color: AppColors.cream, fontSize: 15.5, height: 1.7)),
                ),
              if (_reply.isNotEmpty && _noVoice)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text('لا يوجد صوت عربي للنطق على هذا الجهاز.',
                      style: TextStyle(color: Colors.orangeAccent, fontSize: 11.5)),
                ),
              if (_action != null)
                TextButton.icon(
                  onPressed: _action,
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: Text(_actionLabel!),
                  style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _micButton() {
    return SizedBox(
      width: 56,
      height: 56,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // موجتان متتاليتان أثناء الاستماع
            if (_listening)
              for (final shift in const [0.0, 0.5])
                IgnorePointer(
                  child: Transform.scale(
                    scale: 1 + ((_pulse.value + shift) % 1) * 0.7,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold
                            .withOpacity(0.4 * (1 - (_pulse.value + shift) % 1)),
                      ),
                    ),
                  ),
                ),
            child!,
          ],
        ),
        child: FloatingActionButton(
          heroTag: 'voiceMic',
          tooltip: 'المساعد الصوتي',
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.bgDeep,
          shape: const CircleBorder(),
          onPressed: _toggle,
          child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // الزر في الرئيسية والطواف والسعي فقط؛ نبقي العنصر حيًا حتى لا يضيع الرد
    final visible = widget.tab <= 2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (visible && (_listening || _reply.isNotEmpty)) _bubble(context),
        if (visible) _micButton(),
      ],
    );
  }
}
