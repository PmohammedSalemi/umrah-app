import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/home_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/kaaba_illustration.dart';
import '../../core/widgets/progress_ring.dart';
import '../geo/geo_ui.dart';
import '../guide/guide_screen.dart';

/// بيانات تجريبية الآن، وسنربطها بتقدّم المستخدم الحقيقي لاحقًا
class _Demo {
  static const done = 2;
  static const total = 6;
  static const day = 2;
  static const days = 5;
}

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

class HomeScreen extends StatelessWidget {
  /// 0 الرئيسية، 1 الطواف، 2 السعي، 3 الأدعية، 4 حسابي
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  Widget _in(Widget w, int i) => w;

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isWide(context);
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);
    final app = context.watch<AppState>();
    final tawafDone = app.tawafRounds >= kTawafTotal;
    final saiDone = app.saiTrips >= kSaiTotal;
    final ritualsDone = (tawafDone ? 1 : 0) + (saiDone ? 1 : 0);
    final progress = (app.tawafRounds + app.saiTrips) / (kTawafTotal + kSaiTotal);
    final pct = (progress * 100).round();

    final progressCard = GoldCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('umrahProgress'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  _fmt(context.t('ritualsCompleted'),
                      {'n': '$ritualsDone', 'm': '2'}),
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(_fmt(context.t('percentComplete'), {'p': '$pct'}),
                      style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          ProgressRing(
            value: progress,
            size: 92,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$pct%',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(context.t('completed'),
                    style: const TextStyle(fontSize: 9, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );

    final nextCard = GoldCard(
      onTap: () => onNavigate(tawafDone ? 2 : 1),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('nextRitual'),
                    style: const TextStyle(color: AppColors.goldLight, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(context.t(tawafDone ? 'sai' : 'tawaf'),
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, color: AppColors.gold),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${_fmt(context.t('rounds'), {'n': '7'})} • ${context.t('makkah')}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold),
              color: AppColors.bgDeep,
            ),
            child: Icon(tawafDone ? Icons.directions_walk_rounded : Icons.view_in_ar_rounded,
                color: AppColors.gold),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 4, pad, 96) /* مساحة للميكروفون */,
      child: ContentWidth(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _in(_Header(), 0),
            const SizedBox(height: 16),
            _in(_Hero(onContinue: () => onNavigate(tawafDone ? 2 : 1)), 1),
            const SizedBox(height: 16),
            _in(
              wide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: progressCard),
                          const SizedBox(width: 14),
                          Expanded(child: nextCard),
                        ],
                      ),
                    )
                  : Column(children: [
                      progressCard,
                      const SizedBox(height: 12),
                      nextCard,
                    ]),
              2,
            ),
            const SizedBox(height: 12),
            const MiqatIndicator(),
            const SizedBox(height: 22),
            _in(
              Row(
                children: [
                  Expanded(
                    child: Text(context.t('ritualsGuidance'),
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  ),
                  Text(context.t('viewAll'),
                      style: const TextStyle(color: AppColors.goldLight)),
                  const Icon(Icons.chevron_right, color: AppColors.goldLight, size: 20),
                ],
              ),
              3,
            ),
            const SizedBox(height: 12),
            _in(_RitualGrid(onNavigate: onNavigate), 4),
            const SizedBox(height: 16),
            _in(const _DailyDua(), 5),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold, width: 2),
            color: AppColors.bgDeep,
          ),
          child: const Icon(Icons.mosque_rounded, color: AppColors.gold),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('greeting'),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              Text(
                  context.watch<AppState>().userName.isEmpty
                      ? context.t('demoName')
                      : context.watch<AppState>().userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 13, color: AppColors.gold),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(context.t('demoLocation'),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        ),
        Stack(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold.withOpacity(0.5)),
              ),
              child: const Icon(Icons.notifications_none_rounded, color: AppColors.cream),
            ),
            PositionedDirectional(
              top: 8,
              end: 10,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                    color: AppColors.gold, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  final VoidCallback onContinue;
  const _Hero({required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final height = Responsive.value(context, mobile: 230.0, tablet: 270.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.bgDeep,
          border: Border.all(color: AppColors.gold.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Stack(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FractionallySizedBox(
                widthFactor: 0.66,
                child: const KaabaIllustration(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      AppColors.bgDeep,
                      AppColors.bgDeep.withOpacity(0.85),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.38, 0.75],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 12,
              end: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.bgDeep.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold.withOpacity(0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.nightlight_round, size: 14, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Text(
                      _fmt(context.t('dayOf'),
                          {'n': '${_Demo.day}', 'm': '${_Demo.days}'}),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 18,
              top: 18,
              bottom: 18,
              width: Responsive.value(context, mobile: 190.0, tablet: 280.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.t('umrahJourney'),
                      style: const TextStyle(
                          color: AppColors.gold, fontSize: 11, letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  Text(context.t('yourSacredJourney'),
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800, height: 1.15)),
                  const SizedBox(height: 8),
                  Text(context.t('journeySub'),
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12.5, height: 1.4)),
                  const SizedBox(height: 14),
                  _SmallGoldButton(label: context.t('continueUmrah'), onTap: onContinue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallGoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SmallGoldButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.bgDeep,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward, size: 16, color: AppColors.bgDeep),
          ],
        ),
      ),
    );
  }
}

class _RitualGrid extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _RitualGrid({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      const gap = 12.0;
      // ارتفاع موحّد للبطاقات الأربع يكبر مع حجم الخط فلا يحدث فيض
      final scale = MediaQuery.textScalerOf(context).scale(1.0);
      final h = 158.0 + (scale > 1 ? (scale - 1) * 90 : 0);
      final cols = c.maxWidth >= 700 ? 4 : 2;
      final w = (c.maxWidth - gap * (cols - 1)) / cols;

      Widget tile(IconData icon, String title, String sub, String footer,
              VoidCallback onTap,
              {bool action = false}) =>
          SizedBox(
            width: w,
            height: h,
            child: _RitualTile(
              icon: icon,
              title: title,
              subtitle: sub,
              footer: footer,
              action: action,
              onTap: onTap,
            ),
          );

      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          tile(Icons.view_in_ar_rounded, context.t('startTawaf'),
              context.t('circumambulation'), _fmt(context.t('rounds'), {'n': '7'}),
              () => onNavigate(1),
              action: true),
          tile(Icons.directions_walk_rounded, context.t('startSai'),
              context.t('betweenSafaMarwa'), _fmt(context.t('laps'), {'n': '7'}),
              () => onNavigate(2),
              action: true),
          tile(Icons.menu_book_rounded, context.t('dua'),
              context.t('supplications'), '', () => onNavigate(3),
              action: true),
          tile(Icons.explore_rounded, context.t('guide'),
              context.t('stepByStep'), '', () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const GuideScreen()));
          }, action: true),
        ],
      );
    });
  }
}

class _RitualTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle, footer;
  final bool action;
  final VoidCallback onTap;
  const _RitualTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.footer,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withOpacity(0.7)),
              color: AppColors.bgDeep,
            ),
            child: Icon(icon, color: AppColors.gold, size: 22),
          ),
          const Spacer(),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
          const SizedBox(height: 8),
          Row(
            children: [
              if (action)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.gold.withOpacity(0.7)),
                  ),
                  child: Text(context.t('begin'),
                      style: const TextStyle(color: AppColors.goldLight, fontSize: 12)),
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(footer,
                        style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyDua extends StatefulWidget {
  const _DailyDua();
  @override
  State<_DailyDua> createState() => _DailyDuaState();
}

class _DailyDuaState extends State<_DailyDua> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      child: Row(
        children: [
          const Icon(Icons.nightlight_round, color: AppColors.gold, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.t('dailyDua'),
                    style: const TextStyle(
                        color: AppColors.goldLight,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
                const SizedBox(height: 6),
                const Text(dailyDuaArabic,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontSize: 17, height: 1.7)),
                const SizedBox(height: 4),
                Text(context.t('dailyDuaMeaning'),
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              Clipboard.setData(const ClipboardData(text: dailyDuaArabic));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(context.t('saiCopied'))));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.goldGradient,
                boxShadow: _playing
                    ? [BoxShadow(color: AppColors.gold.withOpacity(0.6), blurRadius: 16)]
                    : null,
              ),
              child: const Icon(Icons.copy_rounded, color: AppColors.bgDeep, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
