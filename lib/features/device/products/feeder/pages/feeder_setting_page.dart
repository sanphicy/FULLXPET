import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/shared/widgets/device_setting_scaffold.dart';
import '../viewmodels/feeder_viewmodel.dart';
import '../widgets/feeder_timer_sheet.dart';
import '../widgets/feeder_wifi_sheet.dart';

class FeederSettingPage extends StatelessWidget {
  final String deviceId;
  const FeederSettingPage({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return _FeederSettingView(deviceId: deviceId);
  }
}

class _FeederSettingView extends StatelessWidget {
  final String deviceId;
  const _FeederSettingView({required this.deviceId});

  /// 弹窗提示用户：定时仅在敞开模式下生效，同意后同时下发定时=true、敞开=true
  Future<void> _handleTimerModeTap(
    BuildContext context,
    FeederViewModel vm, {
    bool openScheduleAfterAgree = true,
  }) async {
    final s = S.of(context)!;
    if (!vm.isTimerEnabled) {
      final bool? confirmed = await context.showAppDialog(
        title: s.timerModeNoticeTitle,
        content: s.timerModeNoticeContent,
        confirmText: s.agreeAndEnable,
        cancelText: s.cancel,
      );

      if (confirmed != true || !context.mounted) return;

      final ok = await vm.enableTimerWithOpenMode();
      if (!context.mounted) return;
      if (!ok) {
        return;
      }
      context.showAppToast(message: s.timerOpenModeEnabled, type: AppToastType.success);
    }

    if (openScheduleAfterAgree && context.mounted) {
      FeederTimerSheet.show(context, vm);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<FeederViewModel>();

    return DeviceSettingScaffold(
      deviceId: deviceId,
      deviceName: vm.deviceName,
      productName: vm.productName,
      displayId: vm.displayId,
      imageUrl: vm.imageUrl,
      isOnline: vm.isOnline,
      firmwareVersion: vm.firmwareVersion,
      showTimezone: false,
      showWifi: true,
      wifiSsid: vm.wifiSsid,
      onWifiTap: () => FeederWifiSheet.show(context, vm),
      customSections: [
        DeviceSettingSectionTitle(title: s.videoSettings),
        DeviceSettingCardGroup(
          children: [
            DeviceSettingTile(
              icon: Icons.flip_camera_android_rounded,
              iconColor: AppColors.primary,
              title: s.videoFlip,
              showDivider: true,
              trailingWidget: Switch(
                value: vm.isVideoFlipped,
                activeThumbColor: AppColors.primary,
                onChanged: (_) => vm.toggleVideoFlip(),
              ),
              onTap: () => vm.toggleVideoFlip(),
            ),
            DeviceSettingTile(
              icon: Icons.access_time_rounded,
              iconColor: AppColors.accentTeal,
              title: s.timeWatermark,
              showDivider: true,
              trailingWidget: Switch(
                value: vm.isTimeWatermarkEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (_) => vm.toggleTimeWatermark(),
              ),
              onTap: () => vm.toggleTimeWatermark(),
            ),
            DeviceSettingTile(
              icon: Icons.motion_photos_on_rounded,
              iconColor: AppColors.accentBlue,
              title: s.motionDetection,
              showDivider: false,
              trailingWidget: Switch(
                value: vm.isMotionDetectionEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (_) => vm.toggleMotionDetection(),
              ),
              onTap: () => vm.toggleMotionDetection(),
            ),
          ],
        ),
        DeviceSettingSectionTitle(title: s.modeAndParams),
        DeviceSettingCardGroup(
          children: [
            DeviceSettingTile(
              icon: Icons.schedule_rounded,
              iconColor: AppColors.primary,
              title: s.timerModeLabel,
              subtitle: vm.isTimerEnabled ? s.timerEnabledHint : s.timerOnlyOpenMode,
              showDivider: true,
              trailingWidget: Switch(
                value: vm.isTimerEnabled,
                activeThumbColor: AppColors.primary,
                onChanged: (val) async {
                  if (val) {
                    await _handleTimerModeTap(context, vm, openScheduleAfterAgree: false);
                  } else {
                    await vm.disableTimerMode();
                  }
                },
              ),
              onTap: () => _handleTimerModeTap(context, vm, openScheduleAfterAgree: true),
            ),
            // 呼唤录音入口暂隐（保留路由与页面代码，待设备端下发播放闭环后恢复）
            DeviceSettingTile(
              icon: Icons.timer_outlined,
              iconColor: AppColors.accentTeal,
              title: s.feedingTimerRange,
              trailingText: vm.singleTimerRange != null
                  ? '${vm.singleTimerRange!.start}-${vm.singleTimerRange!.end}'
                  : s.notSet,
              showDivider: false,
              onTap: () => _handleTimerModeTap(context, vm, openScheduleAfterAgree: true),
            ),
          ],
        ),
      ],
      hasNewFirmware: vm.hasNewFirmware,
      newFirmwareVersion: vm.newFirmwareVersion,
      firmwareType: vm.firmwareType,
      releaseNote: vm.releaseNote,
      isOtaUpdating: vm.isOtaUpdating,
      onStartOtaUpgrade: () => vm.startFirmwareUpgrade(timeoutSeconds: 120),
      onRename: (newName) => vm.updateDeviceName(newName),
      onDelete: () => vm.deleteCurrentDevice(),
    );
  }
}
