import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/routes/app_router.dart';

class DeviceSettingScaffold extends StatefulWidget {
  final String deviceId;
  final String deviceName;
  final String productName;
  final String displayId;
  final String imageUrl;
  final bool isOnline;
  final String firmwareVersion;

  final bool showTimezone;
  final String timezoneText;
  final VoidCallback? onTimezoneTap;

  final bool showWifi;
  final String wifiSsid;
  final VoidCallback? onWifiTap;

  final List<Widget> customSections;

  final bool hasNewFirmware;
  final String newFirmwareVersion;
  final String firmwareType;
  final String releaseNote;
  final bool isOtaUpdating;
  final Future<bool> Function() onStartOtaUpgrade;

  final List<Widget> extraToolTiles;

  final Future<bool> Function(String newName) onRename;
  final Future<bool> Function() onDelete;

  const DeviceSettingScaffold({
    super.key,
    required this.deviceId,
    required this.deviceName,
    required this.productName,
    required this.displayId,
    required this.imageUrl,
    required this.isOnline,
    required this.firmwareVersion,
    this.showTimezone = false,
    this.timezoneText = '',
    this.onTimezoneTap,
    this.showWifi = false,
    this.wifiSsid = '',
    this.onWifiTap,
    this.customSections = const [],
    required this.hasNewFirmware,
    required this.newFirmwareVersion,
    this.firmwareType = '',
    this.releaseNote = '',
    required this.isOtaUpdating,
    required this.onStartOtaUpgrade,
    this.extraToolTiles = const [],
    required this.onRename,
    required this.onDelete,
  });

  @override
  State<DeviceSettingScaffold> createState() => _DeviceSettingScaffoldState();
}

class _DeviceSettingScaffoldState extends State<DeviceSettingScaffold> {
  Future<void> _showRenameDialog(S s) async {
    final trimmed = await context.showAppInputDialog(
      title: s.renameDevice,
      initialValue: widget.deviceName,
      hintText: s.enterNewDeviceName,
      maxLength: 24,
      showCounter: true,
    );
    if (trimmed == null || trimmed.isEmpty || trimmed == widget.deviceName || !mounted) return;

    // 失败时由对应 ViewModel 通过 setError 精准提示，此处仅在成功时弹出成功反馈
    final ok = await widget.onRename(trimmed);
    if (ok && mounted) {
      context.showAppToast(message: s.nameUpdated, type: AppToastType.success);
    }
  }

  Future<void> _confirmDeleteDevice(S s) async {
    final confirmed = await context.showAppDialog(
      title: s.deleteDevice,
      content: s.deleteDeviceConfirm(widget.deviceName),
      confirmText: s.delete,
      isDangerous: true,
    );
    if (confirmed != true || !mounted) return;

    final ok = await widget.onDelete();
    if (mounted) {
      if (ok) {
        context.showAppToast(message: s.deleteSuccess, type: AppToastType.success);
        context.go(AppRoutes.tabDevice);
      } else {
        context.showAppToast(message: s.deleteFailed, type: AppToastType.error);
      }
    }
  }

  String _firmwareTypeLabel(S s) {
    final t = widget.firmwareType.toLowerCase();
    if (t == 'mcu') return s.mcuFirmware;
    if (t == 'module' || t == 'wifi') return s.moduleFirmware;
    return s.deviceFirmware;
  }

  Future<void> _showOtaUpgradeDialog(S s) async {
    if (!widget.isOnline) {
      context.showAppToast(message: s.deviceOfflineError, type: AppToastType.error);
      return;
    }
    final detailNote = widget.releaseNote.trim().isNotEmpty ? widget.releaseNote.trim() : s.otaReleaseNoteFallback;
    final confirmed = await context.showAppDialog(
      titleWidget: Row(
        children: [
          Expanded(
            child: Text(
              s.firmwareUpgrade,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _firmwareTypeLabel(s),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
          ),
        ],
      ),
      contentWidget: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.newFirmwareFound(widget.newFirmwareVersion),
            style: const TextStyle(fontSize: 14, color: AppColors.textMain, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            s.updateContentLabel,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textHint),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(10)),
            child: Text(
              detailNote,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
          ),
        ],
      ),
      confirmText: s.confirmUpgrade,
    );
    if (confirmed != true || !mounted) return;

    // onStartOtaUpgrade 仅表示下发成功并开始后台轮询；失败与超时统一由 DeviceOtaController 精准提示
    final dispatched = await widget.onStartOtaUpgrade();
    if (dispatched && mounted) {
      context.showAppToast(message: s.upgradeDispatched, type: AppToastType.info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.deviceSetting,
        backgroundColor: AppColors.cardBg,
        foregroundColor: AppColors.textMain,
        fallbackRoute: AppRoutes.tabDevice,
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDeviceInfoCard(s),
                const SizedBox(height: 16),
                DeviceSettingSectionTitle(title: s.basicNetworkConfig),
                DeviceSettingCardGroup(
                  children: [
                    DeviceSettingTile(
                      icon: Icons.edit_outlined,
                      iconColor: AppColors.primary,
                      title: s.renameDevice,
                      trailingText: widget.deviceName,
                      showDivider: widget.showTimezone || widget.showWifi,
                      onTap: () => _showRenameDialog(s),
                    ),
                    if (widget.showTimezone)
                      DeviceSettingTile(
                        icon: Icons.public_rounded,
                        iconColor: AppColors.success,
                        title: s.timezoneSetting,
                        trailingText: widget.timezoneText,
                        showDivider: widget.showWifi,
                        onTap: widget.onTimezoneTap,
                      ),
                    if (widget.showWifi)
                      DeviceSettingTile(
                        icon: Icons.wifi_rounded,
                        iconColor: AppColors.accentBlue,
                        title: s.wifiInfo,
                        trailingText: widget.wifiSsid,
                        showDivider: false,
                        onTap: widget.onWifiTap,
                      ),
                  ],
                ),
                ...widget.customSections.expand((section) => [const SizedBox(height: 16), section]),
                const SizedBox(height: 16),
                DeviceSettingSectionTitle(title: s.moreTools),
                DeviceSettingCardGroup(
                  children: [
                    ...widget.extraToolTiles,
                    DeviceSettingTile(
                      icon: Icons.system_update_outlined,
                      iconColor: AppColors.online,
                      title: s.firmwareUpgrade,
                      trailingWidget: _buildOtaTrailingBadge(s),
                      showDivider: false,
                      onTap: widget.isOtaUpdating
                          ? null
                          : () {
                              if (widget.hasNewFirmware) {
                                _showOtaUpgradeDialog(s);
                              } else {
                                context.showAppToast(message: s.latestVersion, type: AppToastType.info);
                              }
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.cardBg,
                      side: const BorderSide(color: AppColors.danger, width: 1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => _confirmDeleteDevice(s),
                    child: Text(
                      s.deleteDevice,
                      style: const TextStyle(color: AppColors.danger, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard(S s) {
    final String modelName = widget.productName;

    return AppCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          AppDeviceImage(
            imageUrl: widget.imageUrl,
            width: 56,
            height: 56,
            borderRadius: 14,
            padding: const EdgeInsets.all(6),
            backgroundColor: AppColors.surfaceGray,
            placeholderIcon: Icons.devices_other_rounded,
            placeholderColor: AppColors.textHint,
            placeholderIconSize: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.deviceName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textMain),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (modelName.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '($modelName)',
                          style: const TextStyle(fontSize: 12, color: AppColors.textHint, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${s.serialNumber}: ${widget.displayId}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
                const SizedBox(height: 2),
                Text(
                  '${s.firmwareVersion}: ${widget.firmwareVersion.isNotEmpty ? widget.firmwareVersion : "-"}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtaTrailingBadge(S s) {
    if (widget.isOtaUpdating) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
          ),
          const SizedBox(width: 6),
          Text(
            s.upgrading,
            style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    if (widget.hasNewFirmware) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            s.newVersionFound(widget.newFirmwareVersion),
            style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textDisabled),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.latestVersion, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
        const SizedBox(width: 4),
        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textDisabled),
      ],
    );
  }
}

class DeviceSettingSectionTitle extends StatelessWidget {
  final String title;
  const DeviceSettingSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textHint),
      ),
    );
  }
}

class DeviceSettingCardGroup extends StatelessWidget {
  final List<Widget> children;
  const DeviceSettingCardGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return AppCard(borderRadius: 18, child: Column(children: children));
  }
}

class DeviceSettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? trailingWidget;
  final bool showDivider;
  final VoidCallback? onTap;

  const DeviceSettingTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.trailingWidget,
    this.showDivider = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textMain),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.textHint)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (trailingWidget != null)
                  trailingWidget!
                else ...[
                  if (trailingText != null && trailingText!.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        trailingText!,
                        style: const TextStyle(fontSize: 13, color: AppColors.textHint),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textDisabled),
                  ],
                ],
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, thickness: 0.5, indent: 50, color: AppColors.divider),
      ],
    );
  }
}
