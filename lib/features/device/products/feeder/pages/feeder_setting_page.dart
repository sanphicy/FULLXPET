import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/shared/widgets/device_setting_scaffold.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/feeder_thing_model.dart';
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

  /// 打开设备音量调节底窗（0-100 数值型 DP 102）
  Future<void> _showVolumeSheet(BuildContext context, FeederViewModel vm) async {
    if (!vm.isOnline) {
      context.showAppToast(message: S.of(context)!.deviceOfflineError, type: AppToastType.error);
      return;
    }
    await _FeederVolumeSheet.show(context, vm);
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
            if (FeederFeatureFlags.audioEnabled) ...[
              DeviceSettingTile(
                icon: Icons.record_voice_over_outlined,
                iconColor: AppColors.accentBlue,
                title: s.callRecording,
                showDivider: true,
                onTap: () => context.push(AppRoutes.feederAudioPath(deviceId)),
              ),
              DeviceSettingTile(
                icon: vm.deviceVolume == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                iconColor: AppColors.primary,
                title: s.deviceVolume,
                trailingText: vm.deviceVolume != null ? '${vm.deviceVolume}%' : s.notSet,
                showDivider: true,
                onTap: () => _showVolumeSheet(context, vm),
              ),
            ],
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

/// 喂食器设备音量调节底部弹窗（0-100 数值型，下发 DP 102）
class _FeederVolumeSheet extends StatefulWidget {
  final FeederViewModel vm;

  const _FeederVolumeSheet({required this.vm});

  static Future<void> show(BuildContext context, FeederViewModel vm) {
    return AppBottomSheet.show<void>(context, useRootNavigator: true, builder: (_) => _FeederVolumeSheet(vm: vm));
  }

  @override
  State<_FeederVolumeSheet> createState() => _FeederVolumeSheetState();
}

class _FeederVolumeSheetState extends State<_FeederVolumeSheet> {
  late int _volume;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _volume = (widget.vm.deviceVolume ?? 50).clamp(0, 100);
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final ok = await widget.vm.setDeviceVolume(_volume);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ok) {
      context.showAppToast(message: S.of(context)!.operationSuccess, type: AppToastType.success);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return PopScope(
      canPop: !_isSubmitting,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.deviceVolume,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textMain),
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 居中数值展示 + 静音提示
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$_volume',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: _volume == 0 ? AppColors.textMuted : AppColors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 2),
                Text(
                  '%',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _volume == 0 ? AppColors.textMuted : AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 滑块 + 左右快捷一键静音(0) / 最大音量(100)
            Row(
              children: [
                IconButton(
                  onPressed: _isSubmitting ? null : () => setState(() => _volume = 0),
                  icon: Icon(
                    Icons.volume_off_rounded,
                    size: 20,
                    color: _volume == 0 ? AppColors.primary : AppColors.textMuted,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.pillGray,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withValues(alpha: 0.14),
                      trackHeight: 5,
                    ),
                    child: Slider(
                      value: _volume.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: _isSubmitting ? null : (val) => setState(() => _volume = val.round().clamp(0, 100)),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting ? null : () => setState(() => _volume = 100),
                  icon: Icon(
                    Icons.volume_up_rounded,
                    size: 20,
                    color: _volume == 100 ? AppColors.primary : AppColors.textMuted,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                ),
              ],
            ),
            const SizedBox(height: 18),

            SizedBox(
              height: 46,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(s.confirm, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
