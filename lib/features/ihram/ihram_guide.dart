import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/l10n/l10n_loader.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/gold_card.dart';
import 'ihram_data.dart';

const _refsEn = [
  'Muslim',
  'Bukhari & Muslim',
  'Muslim',
  'Bukhari & Muslim',
  'Muslim, Ibn Majah',
];

/// المناسك والإرشادات: سنن الإحرام، المحظورات، التلبية والأدعية
class IhramGuide extends StatefulWidget {
  const IhramGuide({super.key});
  @override
  State<IhramGuide> createState() => _IhramGuideState();
}

class _IhramGuideState extends State<IhramGuide> {
  final Set<int> _checked = {};

  Widget _title(String text) => Text(text,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700));

  @override
  Widget build(BuildContext context) {
    final code = context.watch<AppState>().locale.languageCode;
    final ar = code == 'ar';
    String g(int i, String a, String e) => L10n.guide(code, i) ?? (ar ? a : e);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _title(context.t('ihSunnahTitle')),
        const SizedBox(height: 10),
        GoldCard(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < sunnahSteps.length; i++)
                CheckboxListTile(
                  value: _checked.contains(i),
                  onChanged: (v) => setState(() {
                    v == true ? _checked.add(i) : _checked.remove(i);
                  }),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.gold,
                  checkColor: AppColors.bgDeep,
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  title: Text(g(i, sunnahSteps[i].ar, sunnahSteps[i].en),
                      style: TextStyle(
                          height: 1.5,
                          color: _checked.contains(i) ? AppColors.muted : AppColors.cream,
                          decoration:
                              _checked.contains(i) ? TextDecoration.lineThrough : null)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GoldCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            collapsedShape: const Border(),
            iconColor: AppColors.gold,
            collapsedIconColor: AppColors.gold,
            title: Text(context.t('ihProhibTitle'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            childrenPadding: const EdgeInsets.only(bottom: 12),
            children: [
              for (var i = 0; i < ihramRules.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.block, size: 16, color: Colors.orangeAccent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(g(10 + i, ihramRules[i].ar, ihramRules[i].en),
                            style: const TextStyle(height: 1.5)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _title(context.t('ihDuasTitle')),
        const SizedBox(height: 10),
        for (var i = 0; i < ihramDuas.length; i++) ...[
          _duaCard(i, code, ar, g),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.flight, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(context.t('ihFlightNote'),
                  style: const TextStyle(
                      color: AppColors.muted, fontSize: 12.5, height: 1.5)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(context.t('ihDisclaimer'),
            style: TextStyle(
                color: AppColors.muted.withOpacity(0.8),
                fontSize: 11.5,
                fontStyle: FontStyle.italic)),
      ],
    );
  }

  Widget _duaCard(int i, String code, bool ar, String Function(int, String, String) g) {
    final d = ihramDuas[i];
    final meaning = g(23 + i, '', d.meaningEn);
    return GoldCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, size: 18, color: AppColors.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(g(18 + i, d.titleAr, d.titleEn),
                    style: const TextStyle(
                        color: AppColors.goldLight, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Text(d.arabic,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontSize: 21, height: 1.9)),
          ),
          if (!ar && meaning.isNotEmpty && meaning != '-') ...[
            const SizedBox(height: 8),
            Text(meaning,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.5)),
          ],
          const SizedBox(height: 8),
          Center(
            child: Text(ar ? d.ref : _refsEn[i],
                style: const TextStyle(color: AppColors.gold, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
