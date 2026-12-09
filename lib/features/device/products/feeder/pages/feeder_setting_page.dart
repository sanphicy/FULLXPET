import 'package:flutter/material.dart';
import 'package:fullxpet/routes/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/widgets/device_setting_scaffold.dart';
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

  static const Color primaryPurple = Color(0xFF917CEE);

  /// 弹窗提示用户：定时仅在敞开模式下生效，同意后同时下发定时=true、敞开=true
  Future<void> _handleTimerModeTap(
    BuildContext context,
    FeederViewModel vm, {
    bool openScheduleAfterAgree = true,
  }) async {
    final s = S.of(context)!;
    if (!vm.isTimerEnabled) {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(s.timerModeNoticeTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: Text(
              s.timerModeNoticeContent,
              style: const TextStyle(fontSize: 14, color: Color(0xFF555555), height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.cancel, style: const TextStyle(color: Colors.grey)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  s.agreeAndEnable,
                  style: const TextStyle(color: primaryPurple, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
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
              iconColor: primaryPurple,
              title: s.videoFlip,
              showDivider: true,
              trailingWidget: Switch(
                value: vm.isVideoFlipped,
                activeThumbColor: primaryPurple,
                onChanged: (_) => vm.toggleVideoFlip(),
              ),
              onTap: () => vm.toggleVideoFlip(),
            ),
            DeviceSettingTile(
              icon: Icons.access_time_rounded,
              iconColor: const Color(0xFF3B9EBA),
              title: s.timeWatermark,
              showDivider: false,
              trailingWidget: Switch(
                value: vm.isTimeWatermarkEnabled,
                activeThumbColor: primaryPurple,
                onChanged: (_) => vm.toggleTimeWatermark(),
              ),
              onTap: () => vm.toggleTimeWatermark(),
            ),
          ],
        ),
        DeviceSettingSectionTitle(title: s.modeAndParams),
        DeviceSettingCardGroup(
          children: [
            DeviceSettingTile(
              icon: Icons.schedule_rounded,
              iconColor: primaryPurple,
              title: s.timerModeLabel,
              subtitle: vm.isTimerEnabled ? s.timerEnabledHint : s.timerOnlyOpenMode,
              showDivider: true,
              trailingWidget: Switch(
                value: vm.isTimerEnabled,
                activeThumbColor: primaryPurple,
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
            DeviceSettingTile(
              icon: Icons.timer_outlined,
              iconColor: const Color(0xFF3B9EBA),
              title: s.feedingTimerRange,
              trailingText: vm.singleTimerRange != null
                  ? '${vm.singleTimerRange!.start}-${vm.singleTimerRange!.end}'
                  : s.notSet,
              showDivider: false,
              onTap: () => _handleTimerModeTap(context, vm, openScheduleAfterAgree: true),
            ),
            DeviceSettingTile(
              icon: Icons.record_voice_over_outlined,
              iconColor: primaryPurple,
              title: s.callRecording,
              showDivider: false,
              onTap: () => context.push(AppRoutes.feederAudioPath(deviceId)),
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
