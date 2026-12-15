import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class LitterBoxWeighingCard extends StatelessWidget {
  const LitterBoxWeighingCard({super.key});

  ({String text, Color bg, Color fg, Color bar}) _resolveLitterStatus(S s, int grams) {
    if (grams < LitterBoxViewModel.litterRecommendedMinGrams) {
      return (text: s.litterLow, bg: AppColors.warningBg, fg: AppColors.warningAmber, bar: AppColors.warning);
    }
    if (grams > LitterBoxViewModel.litterRecommendedMaxGrams) {
      return (text: s.litterHigh, bg: AppColors.dangerBg, fg: AppColors.danger, bar: AppColors.danger);
    }
    return (text: s.litterNormal, bg: AppColors.onlineBg, fg: AppColors.online, bar: AppColors.online);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<LitterBoxViewModel>();
    final int litterG = vm.litterWeightGrams;
    final int shitG = vm.shitWeightGrams;
    final litterStatus = _resolveLitterStatus(s, litterG);

    return AppCard(
      borderRadius: 22,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.deviceWeight,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: AppColors.pageBg, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 18,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  s.litterRemaining,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: litterStatus.bg,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  litterStatus.text,
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: litterStatus.fg),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildWeightValue(s, litterG),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: vm.litterPercent,
                            minHeight: 5,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation(litterStatus.bar),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(color: AppColors.pageBg, borderRadius: BorderRadius.circular(14)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 18,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              s.wasteBin,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildWeightValue(s, shitG),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightValue(S s, int grams) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          '$grams',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textMain, height: 1),
        ),
        const SizedBox(width: 2),
        Text(
          s.gramUnit,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
