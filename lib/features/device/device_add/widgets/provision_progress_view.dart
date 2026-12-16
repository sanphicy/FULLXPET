import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import '../models/discovered_device.dart';
import '../models/provision_state.dart';

/// 配网底窗状态 2：居中产品图 + 外圈缓动进度环 + 基于 ProvisionPhase 的阶段文案
class ProvisionProgressView extends StatelessWidget {
  final DiscoveredDevice targetDevice;
  final double progress;
  final ProvisionPhase phase;
  final VoidCallback onTitleTap;

  const ProvisionProgressView({
    super.key,
    required this.targetDevice,
    required this.progress,
    required this.phase,
    required this.onTitleTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final double targetProgress = progress.clamp(0.08, 0.99);
    final String stageText = switch (phase) {
      ProvisionPhase.connectingRouter => s.configStep2,
      ProvisionPhase.bindingCloud || ProvisionPhase.succeeded => s.configStep3,
      _ => s.configStep1,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: targetProgress),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (_, animatedValue, __) {
          final int percent = (animatedValue * 100).round().clamp(1, 99);
          return Column(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTitleTap,
                child: SizedBox(
                  width: 136,
                  height: 136,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 136,
                        height: 136,
                        child: CircularProgressIndicator(
                          value: animatedValue,
                          strokeWidth: 4.5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: AppColors.pillGray,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                      AppDeviceImage(
                        imageUrl: targetDevice.iconUrl,
                        width: 96,
                        height: 96,
                        borderRadius: 48,
                        padding: const EdgeInsets.all(14),
                        backgroundColor: AppColors.surfaceGray,
                        fallbackAsset: targetDevice.fallbackAsset,
                        placeholderIcon: Icons.devices_other_rounded,
                        placeholderColor: AppColors.primary,
                        placeholderIconSize: 42,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '$stageText  $percent%',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                s.keepPhoneNearDevice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}
