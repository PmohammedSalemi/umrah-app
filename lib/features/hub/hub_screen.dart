import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/locate_button.dart';
import '../compass/compass_screen.dart';
import '../language/language_screen.dart';
import '../prayer/prayer_screen.dart';
import '../shell/app_shell.dart';

/// الصفحة الثانية: ثلاثة خيارات (المناسك، القبلة، الصلاة)
class HubScreen extends StatefulWidget {
  const HubScreen({super.key});
  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  bool _loading = false;
  String? _errKey;

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _errKey = null;
    });
    final r = await context.read<AppState>().locateMe();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _errKey = r.ok ? null : locErrorKey(r.status);
    });
  }

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final pad = Responsive.value(context, mobile: 16.0, tablet: 32.0);
    final wide = MediaQuery.sizeOf(context).width >= 820;
    final code = app.locale.languageCode.toUpperCase();

    final cards = [
      _HubCard(
        icon: Icons.mosque_rounded,
        title: context.t('hubUmrah'),
        subtitle: context.t('hubUmrahSub'),
        onTap: () => _open(const AppShell()),
      ),
      _HubCard(
        icon: Icons.explore_rounded,
        title: context.t('hubQibla'),
        subtitle: context.t('hubQiblaSub'),
        onTap: () => _open(const CompassScreen()),
      ),
      _HubCard(
        icon: Icons.access_time_filled_rounded,
        title: context.t('hubPrayer'),
        subtitle: context.t('hubPrayerSub'),
        onTap: () => _open(const PrayerScreen()),
      ),
    ];

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => _open(const LanguageScreen(fromSettings: true)),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.gold.withOpacity(0.6)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.public, size: 19, color: AppColors.gold),
                              const SizedBox(width: 6),
                              Text(code,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 13)),
                              const Icon(Icons.keyboard_arrow_down,
                                  size: 18, color: AppColors.gold),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(pad, 4, pad, 28),
                  child: ContentWidth(
                    maxWidth: 980,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t('greeting'),
                            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(
                          app.userName.isEmpty ? context.t('demoName') : app.userName,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 14),
                        _locationRow(context, app),
                        const SizedBox(height: 24),
                        Text(context.t('hubTitle'),
                            style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldLight)),
                        const SizedBox(height: 4),
                        Text(context.t('hubSub'),
                            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                        const SizedBox(height: 16),
                        wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var i = 0; i < cards.length; i++) ...[
                                    Expanded(child: cards[i]),
                                    if (i < cards.length - 1) const SizedBox(width: 16),
                                  ],
                                ],
                              )
                            : Column(
                                children: [
                                  for (final c in cards)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: c,
                                    ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationRow(BuildContext context, AppState app) {
    final has = app.hasLocation;
    return GoldCard(
      padding: const EdgeInsets.all(12),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.gold),
              const SizedBox(width: 10),
              Expanded(
                child: has
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.t('locSaved'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, color: AppColors.goldLight)),
                          Text(
                              '${app.userLat!.toStringAsFixed(4)}°, ${app.userLng!.toStringAsFixed(4)}°',
                              style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                        ],
                      )
                    : Text(context.t('needLoc'),
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12.5, height: 1.4)),
              ),
              const SizedBox(width: 8),
              LocateButton(
                loading: _loading,
                found: has,
                label: context.t('updateLoc'),
                onTap: _loading ? null : _locate,
              ),
            ],
          ),
          if (_errKey != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(context.t(_errKey!),
                  style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const _HubCard(
      {required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.bgDeep,
              border: Border.all(color: AppColors.gold, width: 1.6),
              boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.25), blurRadius: 14)],
            ),
            child: Icon(icon, size: 32, color: AppColors.gold),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.4)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.gold, size: 28),
        ],
      ),
    );
  }
}
