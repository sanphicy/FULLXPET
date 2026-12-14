import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../models/feeder_thing_model.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederControlBoard extends StatelessWidget {
  const FeederControlBoard({super.key});

  void _showModeHelpDialog(BuildContext context) {
    final s = S.of(context)!;
    context.showAppDialog(
      title: s.workModeHelpTitle,
      contentWidget: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHelpItem(s.feederModeOpen, s.openModeHelp),
            const Divider(height: 20, color: AppColors.divider),
            _buildHelpItem(s.feederModeInfrared, s.infraredModeHelp),
            const Divider(height: 20, color: AppColors.divider),
            _buildHelpItem(s.feederModeFaceAi, s.faceAiModeHelp),
            const Divider(height: 20, color: AppColors.divider),
            _buildHelpItem(s.timerModeHelp, s.timerModeHelpDesc),
          ],
        ),
      ),
      confirmText: s.iUnderstand,
      showCancel: false,
    );
  }

  Widget _buildHelpItem(String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Text(desc, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.45)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederViewModel>();
    final timerRange = vm.singleTimerRange;
    final String timerBadgeText = timerRange != null
        ? s.timerBadge('${timerRange.start}-${timerRange.end}')
        : s.timerEnabled;

    return AppCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.workMode,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _showModeHelpDialog(context),
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.help_outline_rounded, size: 16, color: AppColors.textMuted),
                ),
              ),
              if (vm.isTimerEnabled) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        timerBadgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildModePill(
                title: s.feederModeOpen,
                icon: Icons.lock_open_rounded,
                isActive: vm.currentMode == FeederMode.open,
                onTap: () => vm.switchMode(FeederMode.open),
              ),
              const SizedBox(width: 10),
              _buildModePill(
                title: s.feederModeInfrared,
                icon: Icons.sensors_rounded,
                isActive: vm.currentMode == FeederMode.infrared,
                onTap: () => vm.switchMode(FeederMode.infrared),
              ),
              const SizedBox(width: 10),
              _buildModePill(
                title: s.feederModeFaceAi,
                icon: Icons.pets_rounded,
                isActive: vm.currentMode == FeederMode.faceAi,
                onTap: () => vm.switchMode(FeederMode.faceAi),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModePill({
    required String title,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 102,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.pillGray,
            borderRadius: BorderRadius.circular(22),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.26),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(color: AppColors.cardBg, shape: BoxShape.circle),
                child: Icon(icon, color: isActive ? AppColors.primary : AppColors.textMuted, size: 21),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
