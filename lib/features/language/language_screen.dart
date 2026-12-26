import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/languages.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/locate_button.dart';
import '../../core/widgets/map_pin_icon.dart';
import '../hub/hub_screen.dart';

/// الصفحة الأولى: اختيار اللغة + تحديد الموقع الفعلي، ثم الانتقال للصفحة التالية
class LanguageScreen extends StatefulWidget {
  /// true عندما تُفتح الشاشة من داخل التطبيق (للرجوع بدل الانتقال للصفحة التالية)
  final bool fromSettings;
  const LanguageScreen({super.key, this.fromSettings = false});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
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

  Future<void> _continue() async {
    final nav = Navigator.of(context);
    if (widget.fromSettings) {
      nav.pop();
      return;
    }
    await context.read<AppState>().completeOnboarding();
    nav.pushReplacement(MaterialPageRoute(builder: (_) => const HubScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final selected = context.select<AppState, String>((a) => a.locale.languageCode);
    final hPad = Responsive.value(context, mobile: 20.0, tablet: 32.0);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: ContentWidth(
            maxWidth: 480,
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: widget.fromSettings
                        ? IconButton(
                            icon: const Icon(Icons.arrow_back, color: AppColors.gold),
                            onPressed: () => Navigator.of(context).pop(),
                          )
                        : null,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    itemCount: appLanguages.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) return _header(context);
                      final lang = appLanguages[i - 1];
                      return _LangTile(
                        lang: lang,
                        selected: lang.code == selected,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          context.read<AppState>().setLocale(lang.code);
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 14),
                  child: Column(
                    children: [
                      _locationCard(context),
                      const SizedBox(height: 12),
                      GoldButton(
                        label: context.t('continue'),
                        icon: Icons.arrow_forward,
                        onPressed: _continue,
                      ),
                      const SizedBox(height: 8),
                      Text(context.t('tagline'),
                          style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [AppColors.surfaceLight, AppColors.bgDeep]),
            border: Border.all(color: AppColors.gold, width: 2),
            boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.35), blurRadius: 24)],
          ),
          child: const Icon(Icons.public, size: 40, color: AppColors.gold),
        ),
        const SizedBox(height: 14),
        Text(
          context.t('chooseLanguage'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.goldLight,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          context.t('chooseLanguageSub'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.muted, height: 1.5),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _locationCard(BuildContext context) {
    final app = context.watch<AppState>();
    final has = app.hasLocation;
    return GoldCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.bgDeep,
                  border: Border.all(color: AppColors.gold.withOpacity(0.7)),
                ),
                child: const MapPinIcon(size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: has
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(context.t('locSaved'),
                              style: const TextStyle(
                                  color: AppColors.goldLight,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5)),
                          Text(
                              '${app.userLat!.toStringAsFixed(4)}°, ${app.userLng!.toStringAsFixed(4)}°',
                              style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                        ],
                      )
                    : Text(context.t('fpLocHint'),
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12.5, height: 1.4)),
              ),
              const SizedBox(width: 10),
              LocateButton(loading: _loading, found: has, onTap: _loading ? null : _locate),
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

class _LangTile extends StatelessWidget {
  final AppLanguage lang;
  final bool selected;
  final VoidCallback onTap;
  const _LangTile({required this.lang, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.surfaceLight : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.gold : AppColors.gold.withOpacity(0.2),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold.withOpacity(0.7)),
                  color: AppColors.bgDeep,
                ),
                child: Text(
                  lang.code.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lang.native,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    Text(lang.english,
                        style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              Icon(selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? AppColors.gold : AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
