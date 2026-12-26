import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../services/location_service.dart';
import '../theme/app_colors.dart';

/// مفتاح رسالة الخطأ المناسبة لحالة الموقع
String locErrorKey(LocStatus s) => switch (s) {
      LocStatus.serviceOff => 'ihErrOff',
      LocStatus.denied => 'ihErrDenied',
      LocStatus.deniedForever => 'ihErrForever',
      _ => 'ihErr',
    };

class LocateButton extends StatelessWidget {
  final bool loading;
  final bool found;
  final VoidCallback? onTap;
  final String? label;
  const LocateButton({
    super.key,
    required this.loading,
    required this.found,
    required this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.gold),
          color: AppColors.gold.withOpacity(0.12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
              )
            else
              Icon(found ? Icons.refresh : Icons.my_location, size: 16, color: AppColors.gold),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                loading ? context.t('ihLocating') : (label ?? context.t('ihLocate')),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.goldLight, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
