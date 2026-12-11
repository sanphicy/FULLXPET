import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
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
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _bgColor = Color(0xFFF6F7F9);
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF999999);

  void _showRenameDialog(S s) {
    showDialog<String>(
      context: context,
      builder: (ctx) => _RenameDeviceDialog(initialName: widget.deviceName, s: s),
    ).then((trimmed) async {
      if (trimmed == null || trimmed.isEmpty || trimmed == widget.deviceName || !mounted) return;
      final ok = await widget.onRename(trimmed);
      if (mounted) {
        context.showAppToast(
          message: ok ? s.nameUpdated : s.renameFailed,
          type: ok ? AppToastType.success : AppToastType.error,
        );
      }
    });
  }

  void _confirmDeleteDevice(S s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          s.deleteDevice,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _textColor),
        ),
        content: Text(
          s.deleteDeviceConfirm(widget.deviceName),
          style: const TextStyle(fontSize: 14, color: Color(0xFF666666), height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel, style: const TextStyle(color: _subTextColor, fontSize: 14)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await widget.onDelete();
              if (mounted) {
                if (ok) {
                  context.showAppToast(message: s.deleteSuccess, type: AppToastType.success);
                  context.go(AppRoutes.tabDevice);
                } else {
                  context.showAppToast(message: s.deleteFailed, type: AppToastType.error);
                }
              }
            },
            child: Text(
              s.delete,
              style: const TextStyle(color: Color(0xFFF37474), fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _firmwareTypeLabel(S s) {
    final t = widget.firmwareType.toLowerCase();
    if (t == 'mcu') return s.mcuFirmware;
    if (t == 'module' || t == 'wifi') return s.moduleFirmware;
    return s.deviceFirmware;
  }

  void _showOtaUpgradeDialog(S s) {
    if (!widget.isOnline) {
      context.showAppToast(message: s.deviceOfflineError, type: AppToastType.error);
      return;
    }
    final detailNote = widget.releaseNote.trim().isNotEmpty ? widget.releaseNote.trim() : s.otaReleaseNoteFallback;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Expanded(
              child: Text(
                s.firmwareUpgrade,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _textColor),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _primaryPurple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _firmwareTypeLabel(s),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _primaryPurple),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.newFirmwareFound(widget.newFirmwareVersion),
              style: const TextStyle(fontSize: 14, color: Color(0xFF444444), height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              s.updateContentLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _subTextColor),
            ),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFF6F7F9), borderRadius: BorderRadius.circular(10)),
              child: Text(detailNote, style: const TextStyle(fontSize: 12.5, color: Color(0xFF555555), height: 1.45)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel, style: const TextStyle(color: _subTextColor)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryPurple,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              context.showAppToast(message: s.upgradeDispatched, type: AppToastType.info);
              final ok = await widget.onStartOtaUpgrade();
              if (mounted) {
                if (ok) {
                  context.showAppToast(message: s.upgradeSuccess, type: AppToastType.success);
                } else {
                  context.showAppToast(message: s.upgradeTimeout, type: AppToastType.error);
                }
              }
            },
            child: Text(
              s.confirmUpgrade,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          s.deviceSetting,
          style: const TextStyle(color: _textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textColor, size: 20),
          onPressed: () => context.pop(),
        ),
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
                      iconColor: _primaryPurple,
                      title: s.renameDevice,
                      trailingText: widget.deviceName,
                      showDivider: widget.showTimezone || widget.showWifi,
                      onTap: () => _showRenameDialog(s),
                    ),
                    if (widget.showTimezone)
                      DeviceSettingTile(
                        icon: Icons.public_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        title: s.timezoneSetting,
                        trailingText: widget.timezoneText,
                        showDivider: widget.showWifi,
                        onTap: widget.onTimezoneTap,
                      ),
                    if (widget.showWifi)
                      DeviceSettingTile(
                        icon: Icons.wifi_rounded,
                        iconColor: const Color(0xFF5C7CEE),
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
                      iconColor: const Color(0xFF52C41A),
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
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFF37474), width: 1),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    onPressed: () => _confirmDeleteDevice(s),
                    child: Text(
                      s.deleteDevice,
                      style: const TextStyle(color: Color(0xFFF37474), fontSize: 15, fontWeight: FontWeight.bold),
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
    final String imgUrl = widget.imageUrl;
    final String modelName = widget.productName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: const Color(0xFFF7F7FA), borderRadius: BorderRadius.circular(14)),
            child: imgUrl.isNotEmpty
                ? Image.network(
                    imgUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.devices_other, color: Colors.grey),
                  )
                : const Icon(Icons.devices_other, color: Colors.grey, size: 28),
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
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (modelName.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '($modelName)',
                          style: const TextStyle(fontSize: 12, color: _subTextColor, fontWeight: FontWeight.w500),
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
                  style: const TextStyle(fontSize: 11, color: _subTextColor),
                ),
                const SizedBox(height: 2),
                Text(
                  '${s.firmwareVersion}: ${widget.firmwareVersion.isNotEmpty ? widget.firmwareVersion : "-"}',
                  style: const TextStyle(fontSize: 11, color: _subTextColor),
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
            child: CircularProgressIndicator(color: _primaryPurple, strokeWidth: 2),
          ),
          const SizedBox(width: 6),
          Text(
            s.upgrading,
            style: const TextStyle(fontSize: 12, color: _primaryPurple, fontWeight: FontWeight.bold),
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
            decoration: const BoxDecoration(color: Color(0xFFF37474), shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            s.newVersionFound(widget.newFirmwareVersion),
            style: const TextStyle(fontSize: 12, color: Color(0xFFF37474), fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.latestVersion, style: const TextStyle(fontSize: 12, color: _subTextColor)),
        const SizedBox(width: 4),
        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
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
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF999999)),
      ),
    );
  }
}

class DeviceSettingCardGroup extends StatelessWidget {
  final List<Widget> children;
  const DeviceSettingCardGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(children: children),
    );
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
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(subtitle!, style: const TextStyle(fontSize: 12, color: Color(0xFF999999))),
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
                        style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  if (onTap != null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  ],
                ],
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, thickness: 0.5, indent: 50, color: Color(0xFFF0EFF5)),
      ],
    );
  }
}

class _RenameDeviceDialog extends StatefulWidget {
  final String initialName;
  final S s;

  const _RenameDeviceDialog({required this.initialName, required this.s});

  @override
  State<_RenameDeviceDialog> createState() => _RenameDeviceDialogState();
}

class _RenameDeviceDialogState extends State<_RenameDeviceDialog> {
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF999999);

  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        s.renameDevice,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _textColor),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 24,
        decoration: InputDecoration(
          hintText: s.enterNewDeviceName,
          hintStyle: const TextStyle(color: _subTextColor, fontSize: 14),
          filled: true,
          fillColor: const Color(0xFFF6F7F9),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel, style: const TextStyle(color: _subTextColor, fontSize: 14)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(
            s.confirm,
            style: const TextStyle(color: _primaryPurple, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
