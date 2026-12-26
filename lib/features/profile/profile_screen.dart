import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/languages.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/progress_ring.dart';
import '../geo/geo_alerts.dart';
import '../geo/geo_ui.dart';
import '../sai/sai_data.dart';
import '../language/language_screen.dart';

const kAppVersion = '1.0.0';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final app = context.read<AppState>();
    final ctrl = TextEditingController(text: app.userName);
    final saved = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(c.t('editName')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 24,
          textInputAction: TextInputAction.done,
          onSubmitted: (v) => Navigator.pop(c, v),
          decoration: InputDecoration(
            hintText: c.t('nameHint'),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.gold.withOpacity(0.4)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.gold),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(c.t('cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(c, ctrl.text),
            child: Text(c.t('save'), style: const TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
    if (saved != null) app.setUserName(saved);
  }

  Future<void> _resetAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: Text(c.t('resetAllConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.t('confirmReset'), style: const TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AppState>().resetAllProgress();
      if (context.mounted) await context.read<GeoAlerts>().resetTrip();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(tr(context, 'resetDone', listen: false))));
      }
    }
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(t,
            style: const TextStyle(
                fontSize: 13,
                letterSpacing: 1,
                fontWeight: FontWeight.w800,
                color: AppColors.goldLight)),
      );

  Widget _in(Widget w, int i) => w;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);
    final name = app.userName.isEmpty ? context.t('demoName') : app.userName;
    final initial = app.userName.isEmpty ? '' : app.userName.characters.first.toUpperCase();
    final progress = (app.tawafRounds + app.saiTrips) / (kTawafTotal + saiTotal);
    final lang = languageByCode(app.locale.languageCode);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, 28),
      child: ContentWidth(
        maxWidth: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _in(
              GoldCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    ProgressRing(
                      value: progress,
                      size: 82,
                      stroke: 5,
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: AppColors.bgDeep),
                        child: initial.isEmpty
                            ? const Icon(Icons.mosque_rounded, color: AppColors.gold, size: 28)
                            : Text(initial,
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.goldLight)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.t('yourName'),
                              style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                          Text(name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.t('editName'),
                      onPressed: () => _editName(context),
                      icon: const Icon(Icons.edit_rounded, color: AppColors.gold),
                    ),
                  ],
                ),
              ),
              0,
            ),
            const SizedBox(height: 16),
            _in(_title(context.t('yourProgress')), 1),
            _in(
              GoldCard(
                child: Column(
                  children: [
                    _bar(
                      Icons.view_in_ar_rounded,
                      _fmt(context.t('tawafProgress'),
                          {'n': '${app.tawafRounds}', 'm': '$kTawafTotal'}),
                      app.tawafRounds / kTawafTotal,
                    ),
                    const SizedBox(height: 14),
                    _bar(
                      Icons.directions_walk_rounded,
                      _fmt(context.t('saiProgress'),
                          {'n': '${app.saiTrips}', 'm': '$saiTotal'}),
                      app.saiTrips / saiTotal,
                    ),
                  ],
                ),
              ),
              2,
            ),
            const SizedBox(height: 16),
            _in(_title(context.t('settings')), 3),
            _in(
              GoldCard(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.public, color: AppColors.gold),
                      title: Text(context.t('language')),
                      subtitle: Text(lang.native,
                          style: const TextStyle(color: AppColors.muted)),
                      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => const LanguageScreen(fromSettings: true),
                      )),
                    ),
                    Divider(height: 1, color: AppColors.gold.withOpacity(0.15)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.text_fields_rounded, color: AppColors.gold),
                              const SizedBox(width: 16),
                              Expanded(child: Text(context.t('textSize'))),
                              Text('${(app.fontScale * 100).round()}%',
                                  style: const TextStyle(color: AppColors.muted)),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: AppColors.gold,
                              thumbColor: AppColors.goldLight,
                              inactiveTrackColor: AppColors.gold.withOpacity(0.2),
                              overlayColor: AppColors.gold.withOpacity(0.15),
                            ),
                            child: Slider(
                              value: app.fontScale,
                              min: 0.85,
                              max: 1.4,
                              divisions: 11,
                              onChanged: (v) => app.setFontScale(v, save: false),
                              onChangeEnd: (v) => app.setFontScale(v),
                            ),
                          ),
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text('بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ',
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(fontSize: 20, color: AppColors.goldLight)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppColors.gold.withOpacity(0.15)),
                    ListTile(
                      leading: const Icon(Icons.restart_alt_rounded, color: Colors.orangeAccent),
                      title: Text(context.t('resetAll'),
                          style: const TextStyle(color: Colors.orangeAccent)),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        _resetAll(context);
                      },
                    ),
                  ],
                ),
              ),
              4,
            ),
            const SizedBox(height: 12),
            const GeoSettings(),
            const SizedBox(height: 16),
            _in(_title(context.t('about')), 5),
            _in(
              GoldCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SecretTap(
                        child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold),
                            color: AppColors.bgDeep,
                          ),
                          child: const Icon(Icons.mosque_rounded, color: AppColors.gold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Umrah Companion',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                              Text(_fmt(context.t('version'), {'v': kAppVersion}),
                                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ],
                    )),
                    const SizedBox(height: 14),
                    Text(context.t('aboutApp'),
                        style: const TextStyle(height: 1.6, color: AppColors.cream)),
                    const SizedBox(height: 12),
                    _note(Icons.lock_outline_rounded, context.t('privacyNote')),
                    const SizedBox(height: 8),
                    _note(Icons.info_outline_rounded, context.t('aboutDisclaimer')),
                  ],
                ),
              ),
              6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(IconData icon, String label, double value) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.gold),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => LinearProgressIndicator(
              value: v,
              minHeight: 9,
              backgroundColor: AppColors.gold.withOpacity(0.15),
              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _note(IconData icon, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.55)),
          ),
        ],
      );
}
