import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/gold_card.dart';
import '../../core/widgets/kaaba_illustration.dart';
import '../../core/widgets/progress_ring.dart';
import 'auto_tawaf_card.dart';
import 'tawaf_data.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

class TawafScreen extends StatelessWidget {
  final VoidCallback onGoSai;
  const TawafScreen({super.key, required this.onGoSai});

  @override
  Widget build(BuildContext context) {
    final rounds = context.watch<AppState>().tawafRounds;
    final done = rounds >= kTawafTotal;
    final wide = Responsive.isWide(context);
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);
    final w = MediaQuery.sizeOf(context).width;
    final ringSize =
        wide ? 340.0 : (w - pad * 2 - 24).clamp(220.0, 320.0).toDouble();
    final currentRound = done ? kTawafTotal : rounds + 1;
    final duaIndex = done ? kTawafTotal - 1 : rounds;

    final counter = Column(
      children: [
        _Ring(rounds: rounds, size: ringSize),
        const SizedBox(height: 22),
        _Steps(rounds: rounds),
        const SizedBox(height: 22),
        done ? _DoneCard(onGoSai: onGoSai) : const _LapButton(),
        const SizedBox(height: 8),
        _Tools(rounds: rounds),
        const SizedBox(height: 16),
        const AutoTawafCard(),
      ],
    );
    final dua = _DuaCard(index: duaIndex);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 0, pad, 96),
      child: ContentWidth(
        maxWidth: 900,
        child: Column(
          children: [
            Text(context.t('tawaf'),
                style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.goldLight)),
            const SizedBox(height: 4),
            Text(context.t('tawafSub'),
                style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                _Chip(icon: Icons.location_on, text: context.t('masjidHaram')),
                _Chip(
                  icon: Icons.nightlight_round,
                  text: _fmt(context.t('roundOf'),
                      {'n': '$currentRound', 'm': '$kTawafTotal'}),
                ),
              ],
            ),
            const SizedBox(height: 20),
            wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: counter),
                      const SizedBox(width: 28),
                      Expanded(child: dua),
                    ],
                  )
                : Column(children: [counter, const SizedBox(height: 18), dua]),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Chip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.gold),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final int rounds;
  final double size;
  const _Ring({required this.rounds, required this.size});

  @override
  Widget build(BuildContext context) {
    return ProgressRing(
      value: rounds / kTawafTotal,
      size: size,
      stroke: 10,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ClipOval(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const KaabaIllustration(),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.transparent,
                      Colors.black.withOpacity(0.55),
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(8, size * 0.1, 8, size * 0.07),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (c, a) => ScaleTransition(
                                  scale: a, child: FadeTransition(opacity: a, child: c)),
                              child: Text('$rounds',
                                  key: ValueKey(rounds),
                                  style: TextStyle(
                                      fontSize: size * 0.2,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.goldLight)),
                            ),
                            const SizedBox(width: 6),
                            Text(_fmt(context.t('ofTotal'), {'m': '$kTawafTotal'}),
                                style: const TextStyle(
                                    fontSize: 15, color: AppColors.goldLight)),
                          ],
                        ),
                        Text(context.t('roundsCompleted'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                      ),
                      child: Text(
                          _fmt(context.t('roundsTotal'), {'n': '$kTawafTotal'}),
                          style: const TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  final int rounds;
  const _Steps({required this.rounds});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 1; i <= kTawafTotal; i++) {
      final isDone = i <= rounds;
      final isCurrent = i == rounds + 1;
      children.add(AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? AppColors.gold.withOpacity(0.18) : AppColors.bgDeep,
          border: Border.all(
            color: isDone || isCurrent
                ? AppColors.gold
                : AppColors.gold.withOpacity(0.25),
            width: isCurrent ? 2.2 : 1.2,
          ),
          boxShadow: isCurrent
              ? [BoxShadow(color: AppColors.gold.withOpacity(0.45), blurRadius: 12)]
              : null,
        ),
        child: isDone
            ? const Icon(Icons.check, size: 18, color: AppColors.gold)
            : Text('$i',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                    color: isCurrent ? AppColors.goldLight : AppColors.muted)),
      ));
      if (i < kTawafTotal) {
        children.add(Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            color: i <= rounds
                ? AppColors.gold.withOpacity(0.7)
                : AppColors.gold.withOpacity(0.15),
          ),
        ));
      }
    }
    return Row(children: children);
  }
}

class _LapButton extends StatelessWidget {
  const _LapButton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: GoldButton(
            label: context.t('completeLap'),
            icon: Icons.check_circle_outline,
            onPressed: () {
              HapticFeedback.heavyImpact();
              context.read<AppState>().completeTawafLap();
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(context.t('tapAfter'),
                style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            const SizedBox(width: 6),
            const Icon(Icons.touch_app, size: 16, color: AppColors.muted),
          ],
        ),
      ],
    );
  }
}

class _Tools extends StatelessWidget {
  final int rounds;
  const _Tools({required this.rounds});

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        content: Text(c.t('resetConfirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: Text(c.t('cancel'))),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(c.t('confirmReset'),
                  style: const TextStyle(color: AppColors.gold))),
        ],
      ),
    );
    if (ok == true && context.mounted) context.read<AppState>().resetTawaf();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton.icon(
          onPressed: rounds > 0
              ? () {
                  HapticFeedback.selectionClick();
                  context.read<AppState>().undoTawafLap();
                }
              : null,
          icon: const Icon(Icons.undo, size: 18),
          label: Text(context.t('undo')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: rounds > 0 ? () => _confirmReset(context) : null,
          icon: const Icon(Icons.refresh, size: 18),
          label: Text(context.t('reset')),
          style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
        ),
      ],
    );
  }
}

class _DoneCard extends StatelessWidget {
  final VoidCallback onGoSai;
  const _DoneCard({required this.onGoSai});

  @override
  Widget build(BuildContext context) {
    return GoldCard(
      child: Column(
        children: [
          const Icon(Icons.verified_rounded, size: 44, color: AppColors.gold),
          const SizedBox(height: 8),
          Text(context.t('tawafDone'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.goldLight)),
          const SizedBox(height: 6),
          Text(context.t('tawafDoneSub'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: GoldButton(
              label: context.t('goSai'),
              icon: Icons.arrow_forward,
              onPressed: onGoSai,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.92, 0.92), curve: Curves.easeOutBack);
  }
}

class _DuaCard extends StatelessWidget {
  final int index;
  const _DuaCard({required this.index});

  static const _meanKeys = [
    'mTawaf1', 'dailyDuaMeaning', 'mTawaf3', 'mTawaf4', 'saiMeanWalk', 'mTawaf6', 'mTawaf7',
  ];

  @override
  Widget build(BuildContext context) {
    final isAr = context.watch<AppState>().locale.languageCode == 'ar';
    final d = tawafDuas[index];
    final meaning = isAr ? '' : context.t(_meanKeys[index]);
    return GoldCard(
      padding: const EdgeInsets.all(18),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: Column(
          key: ValueKey(index),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: AppColors.gold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(context.t('duaForLap'),
                      style: const TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 12,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: Text(d.arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 22, height: 1.9)),
            ),
            if (meaning.isNotEmpty && meaning != '-') ...[
              const SizedBox(height: 10),
              Text(meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.muted, height: 1.5)),
            ],
            const SizedBox(height: 10),
            Center(
              child: Text(isAr ? d.refAr : d.refEn,
                  style: const TextStyle(color: AppColors.gold, fontSize: 12)),
            ),
            const SizedBox(height: 10),
            Text(context.t('duaNote'),
                style: TextStyle(
                    color: AppColors.muted.withOpacity(0.8),
                    fontSize: 11,
                    fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
