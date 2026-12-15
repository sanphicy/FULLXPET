import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_wheel_picker_sheet.dart';
import 'package:fullxpet/core/utils/time_utils.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';
import 'package:fullxpet/features/device/shared/widgets/device_setting_scaffold.dart';
import 'package:fullxpet/routes/app_router.dart';
import 'plasma_schedule_sheet.dart';

class LitterBoxSettingView extends StatelessWidget {
  final String deviceId;
  final bool showPlasmaOption;
  final bool showWeighingOption;

  const LitterBoxSettingView({
    super.key,
    required this.deviceId,
    required this.showPlasmaOption,
    required this.showWeighingOption,
  });

  Future<void> _pickDndTime(BuildContext context, LitterBoxViewModel vm) async {
    final currentRange = vm.dndTimeRange;
    final start = await showTimePicker(
      context: context,
      initialTime: TimeUtils.parseTimeOfDay(
        currentRange['start'],
        const TimeOfDay(hour: 22, minute: 0),
      ),
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (start == null || !context.mounted) return;

    final end = await showTimePicker(
      context: context,
      initialTime: TimeUtils.parseTimeOfDay(
        currentRange['end'],
        const TimeOfDay(hour: 6, minute: 0),
      ),
      initialEntryMode: TimePickerEntryMode.input,
    );
    if (end == null) return;

    await vm.setDndTime(
      TimeUtils.formatTimeOfDay(start),
      TimeUtils.formatTimeOfDay(end),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<LitterBoxViewModel>();

    return DeviceSettingScaffold(
      deviceId: deviceId,
      deviceName: vm.deviceName,
      productName: vm.productName,
      displayId: vm.displayId,
      imageUrl: vm.imageUrl,
      isOnline: vm.isOnline,
      firmwareVersion: vm.firmwareVersion,
      showTimezone: true,
      timezoneText: vm.currentTimeZoneOffset,
      onTimezoneTap: () => context.push(AppRoutes.timezonePath(deviceId)),
      showWifi: true,
      wifiSsid: vm.wifiSsid,
      onWifiTap: () => context.push(AppRoutes.deviceWifiPath(deviceId)),
      customSections: [
        DeviceSettingSectionTitle(title: s.modeAndParams),
        DeviceSettingCardGroup(
          children: [
            DeviceSettingTile(
              icon: Icons.autorenew_rounded,
              iconColor: AppColors.primary,
              title: s.autoModeDelay,
              trailingText: '${vm.autoDelayMinutes} ${s.minutesUnit}',
              showDivider: true,
              onTap: () {
                AppWheelPickerSheet.show(
                  context,
                  title: s.autoModeDelay,
                  items: vm.autoModeOptions
                      .map((e) => '$e ${s.minutesUnit}')
                      .toList(),
                  initialIndex: vm.autoModeIndex,
                  onConfirm: (int index) => vm.updateAutoModeDelay(index),
                );
              },
            ),
            if (showPlasmaOption)
              DeviceSettingTile(
                icon: Icons.bubble_chart_rounded,
                iconColor: AppColors.primary,
                title: s.plasmaDeodorizeMode,
                trailingText: vm.isPlasmaAlwaysOn
                    ? s.alwaysOnMode
                    : s.cycleMode,
                showDivider: true,
                onTap: () => PlasmaScheduleSheet.show(context, vm, s),
              ),
            DeviceSettingTile(
              icon: Icons.nightlight_round,
              iconColor: AppColors.accentBlue,
              title: s.dndTimeRange,
              trailingText: vm.dndRangeText,
              showDivider: true,
              onTap: () => _pickDndTime(context, vm),
            ),
            DeviceSettingTile(
              icon: Icons.timer_rounded,
              iconColor: AppColors.accentTeal,
              title: s.timerSchedule,
              trailingText: vm.timerList.isNotEmpty
                  ? s.timerGroupsSet(vm.timerList.length)
                  : null,
              showDivider: false,
              onTap: () => context.push(AppRoutes.deviceTimerPath(deviceId)),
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
      extraToolTiles: [
        if (showWeighingOption)
          DeviceSettingTile(
            icon: Icons.monitor_weight_outlined,
            iconColor: AppColors.accentPeach,
            title: s.weighingCalibration,
            showDivider: true,
            onTap: () => context.push(AppRoutes.deviceWeighingPath(deviceId)),
          ),
      ],
      onRename: (newName) => vm.updateDeviceName(newName),
      onDelete: () => vm.deleteCurrentDevice(),
    );
  }
}
