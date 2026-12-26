import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/l10n_loader.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_card.dart';
import '../ihram/ihram_data.dart';
import '../sai/sai_data.dart';
import '../tawaf/tawaf_data.dart';

String _fmt(String text, Map<String, String> values) {
  var out = text;
  values.forEach((k, v) => out = out.replaceAll('{$k}', v));
  return out;
}

const _ihramRefsEn = [
  'Muslim',
  'Bukhari & Muslim',
  'Muslim',
  'Bukhari & Muslim',
  'Muslim, Ibn Majah',
];

class _Dua {
  final String id, group, title, subtitle, arabic, meaning;
  final bool current;
  const _Dua({
    required this.id,
    required this.group,
    required this.title,
    required this.subtitle,
    required this.arabic,
    required this.meaning,
    this.current = false,
  });
}

class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});
  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> {
  String _group = 'all';

  List<_Dua> _all(BuildContext context, String code, int tawafRounds) {
    final ar = code == 'ar';
    String g(int i, String fallback) => L10n.guide(code, i) ?? fallback;
    String clean(String m) => (ar || m == '-') ? '' : m;
    final out = <_Dua>[];

    // الإحرام
    for (var i = 0; i < ihramDuas.length; i++) {
      final d = ihramDuas[i];
      out.add(_Dua(
        id: 'ih$i',
        group: 'ihram',
        title: g(18 + i, ar ? d.titleAr : d.titleEn),
        subtitle: ar ? d.ref : _ihramRefsEn[i],
        arabic: d.arabic,
        meaning: clean(g(23 + i, d.meaningEn)),
      ));
    }

    // الطواف
    const tawafMean = [
      'mTawaf1', 'dailyDuaMeaning', 'mTawaf3', 'mTawaf4', 'saiMeanWalk', 'mTawaf6', 'mTawaf7',
    ];
    final cur = tawafRounds >= kTawafTotal ? kTawafTotal - 1 : tawafRounds;
    for (var i = 0; i < tawafDuas.length; i++) {
      final d = tawafDuas[i];
      out.add(_Dua(
        id: 'tw$i',
        group: 'tawaf',
        title: _fmt(context.t('roundOf'), {'n': '${i + 1}', 'm': '$kTawafTotal'}),
        subtitle: ar ? d.refAr : d.refEn,
        arabic: d.arabic,
        meaning: clean(context.t(tawafMean[i])),
        current: i == cur,
      ));
    }

    // السعي
    out.add(_Dua(
      id: 'sa0',
      group: 'sai',
      title: context.t('saiDuaStart'),
      subtitle: ar ? 'مسلم' : 'Muslim; Al-Baqarah 2:158',
      arabic: saiDuaStartAr,
      meaning: clean(context.t('saiMeanStart')),
    ));
    out.add(_Dua(
      id: 'sa1',
      group: 'sai',
      title: context.t('saiDuaTop'),
      subtitle: ar ? 'مسلم' : 'Muslim',
      arabic: saiDuaTopAr,
      meaning: clean(context.t('saiMeanTop')),
    ));
    out.add(_Dua(
      id: 'sa2',
      group: 'sai',
      title: context.t('saiDuaWalk'),
      subtitle: ar ? 'المؤمنون: 118' : "Al-Mu'minun 23:118",
      arabic: saiDuaWalkAr,
      meaning: clean(context.t('saiMeanWalk')),
    ));
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final code = app.locale.languageCode;
    final pad = Responsive.value(context, mobile: 16.0, tablet: 28.0);

    final all = _all(context, code, app.tawafRounds);
    final items = all.where((d) {
      if (_group == 'all') return true;
      if (_group == 'fav') return app.isFav(d.id);
      return d.group == _group;
    }).toList();

    final groups = <(String, String)>[
      ('all', context.t('catAll')),
      ('ihram', context.t('ihram')),
      ('tawaf', context.t('tawaf')),
      ('sai', context.t('sai')),
      ('fav', context.t('catFav')),
    ];

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ContentWidth(
            maxWidth: 760,
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.t('duasTitle'),
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.goldLight)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.view_in_ar_rounded, size: 15, color: AppColors.gold),
                            const SizedBox(width: 6),
                            Text('${app.tawafRounds} / $kTawafTotal',
                                style: const TextStyle(
                                    fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(context.t('duasSub'),
                      style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final g in groups)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: _GroupChip(
                              label: g.$2,
                              selected: _group == g.$1,
                              icon: g.$1 == 'fav' ? Icons.bookmark_rounded : null,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _group = g.$1);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.bookmark_border_rounded,
                                size: 52, color: AppColors.gold),
                            const SizedBox(height: 12),
                            Text(context.t('noFav'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: AppColors.muted, height: 1.6)),
                          ],
                        ).animate().fadeIn(duration: 350.ms),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final d = items[i];
              return ContentWidth(
                maxWidth: 760,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DuaCard(key: ValueKey(d.id), dua: d, ar: code == 'ar'),
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: ContentWidth(
            maxWidth: 760,
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, 8, pad, 28),
              child: Row(
                children: [
                  Expanded(
                    child: _Feature(
                        icon: Icons.verified_outlined, label: context.t('featAuthentic')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Feature(
                        icon: Icons.cloud_off_outlined, label: context.t('featOffline')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback onTap;
  const _GroupChip(
      {required this.label, required this.selected, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.goldGradient : null,
          color: selected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: selected ? Colors.transparent : AppColors.gold.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: selected ? AppColors.bgDeep : AppColors.gold),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.bgDeep : AppColors.cream)),
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: AppColors.gold),
          const SizedBox(width: 8),
          Flexible(
            child: Text(label,
                maxLines: 2,
                style: const TextStyle(fontSize: 12.5, color: AppColors.cream)),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends StatefulWidget {
  final _Dua dua;
  final bool ar;
  const _DuaCard({super.key, required this.dua, required this.ar});

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  bool _open = true;

  Future<void> _copy() async {
    final d = widget.dua;
    final text = [d.title, d.arabic, if (d.meaning.isNotEmpty) d.meaning, d.subtitle].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(context.t('saiCopied')), duration: const Duration(seconds: 2)));
  }

  Future<void> _fav() async {
    HapticFeedback.mediumImpact();
    final added = await context.read<AppState>().toggleFavorite(widget.dua.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(context.t(added ? 'duaSaved' : 'duaUnsaved')),
          duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dua;
    final fav = context.select<AppState, bool>((a) => a.isFav(d.id));
    final hasMeaning = d.meaning.isNotEmpty;

    return GoldCard(
      glow: d.current,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
      onTap: hasMeaning ? () => setState(() => _open = !_open) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (d.current)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: const Icon(Icons.circle, size: 9, color: AppColors.gold)
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .fade(begin: 0.3, end: 1, duration: 900.ms),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.title,
                        style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.goldLight)),
                    const SizedBox(height: 2),
                    Text(d.subtitle,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                tooltip: context.t('catFav'),
                onPressed: _fav,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    fav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    key: ValueKey(fav),
                    color: AppColors.gold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: SizedBox(
              width: double.infinity,
              child: Text(d.arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(fontSize: 21, height: 1.95)),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: (hasMeaning && _open)
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8, end: 8),
                    child: Text(d.meaning,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.muted, height: 1.55, fontSize: 13.5)),
                  )
                : const SizedBox(width: double.infinity),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (hasMeaning)
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 250),
                  child: const Icon(Icons.keyboard_arrow_down_rounded,
                      color: AppColors.muted),
                ),
              TextButton.icon(
                onPressed: _copy,
                icon: const Icon(Icons.copy_rounded, size: 17),
                label: Text(context.t('copy')),
                style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
