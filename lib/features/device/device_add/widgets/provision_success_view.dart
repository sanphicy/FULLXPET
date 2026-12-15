import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/discovered_device.dart';

/// 配网底窗状态 3：绿色对勾 + 设备展示名 + 进入设备 / 完成操作按钮
class ProvisionSuccessView extends StatelessWidget {
  final DiscoveredDevice targetDevice;
  final String boundDeviceId;
  final String boundProductId;

  const ProvisionSuccessView({
    super.key,
    required this.targetDevice,
    required this.boundDeviceId,
    required this.boundProductId,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final String displayName = targetDevice.displayName.isNotEmpty ? targetDevice.displayName : targetDevice.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 6),
        Center(
          child: Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(color: AppColors.successBgSoft, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, size: 42, color: AppColors.successDark),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          s.addSuccess,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 28),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.go(AppRoutes.tabDevice);
              if (boundDeviceId.isNotEmpty) {
                router.push(AppRoutes.deviceManagerPath(boundDeviceId, productId: boundProductId));
              }
            },
            child: Text(s.enterDevice, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: TextButton(
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.go(AppRoutes.tabDevice);
            },
            child: Text(
              s.done,
              style: const TextStyle(fontSize: 14.5, color: AppColors.textMuted, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
