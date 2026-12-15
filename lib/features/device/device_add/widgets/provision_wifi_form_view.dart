import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/password_text_field.dart';
import '../device_add_provider.dart';
import '../models/discovered_device.dart';
import 'wifi_picker_sheet.dart';

/// 配网底窗状态 1：设备信息头部 + Wi-Fi 名称/密码表单 + 连接/下发主按钮
class ProvisionWifiFormView extends StatelessWidget {
  final DiscoveredDevice targetDevice;
  final DeviceAddProvider provider;
  final TextEditingController ssidController;
  final TextEditingController passwordController;
  final bool isAutoFilledPassword;
  final bool rememberPassword;
  final VoidCallback onTitleTap;
  final ValueChanged<String> onSsidChanged;
  final Future<void> Function(String ssid) onWifiSelected;
  final ValueChanged<bool> onRememberPasswordChanged;

  const ProvisionWifiFormView({
    super.key,
    required this.targetDevice,
    required this.provider,
    required this.ssidController,
    required this.passwordController,
    required this.isAutoFilledPassword,
    required this.rememberPassword,
    required this.onTitleTap,
    required this.onSsidChanged,
    required this.onWifiSelected,
    required this.onRememberPasswordChanged,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final String displayName = targetDevice.displayName.isNotEmpty
        ? targetDevice.displayName
        : targetDevice.name;

    final bool isHardDisconnected =
        provider.hasError &&
        provider.errorMsg == DeviceAddProvider.kBleDisconnectedPrompt;
    final bool isSoftDisconnected =
        provider.configStep == 0 &&
        !provider.isFetchingWifi &&
        !provider.isReconnecting &&
        !provider.isBleConnected;
    final bool isBusyConnecting =
        (provider.isFetchingWifi || provider.isReconnecting) &&
        !isHardDisconnected;

    String buttonText = s.startConfig;
    if (isHardDisconnected) {
      buttonText = s.backToReselect;
    } else if (provider.isReconnecting) {
      buttonText = s.reconnectingDevice;
    } else if (provider.isFetchingWifi) {
      buttonText = s.connectingDevice;
    } else if (isSoftDisconnected) {
      buttonText = s.tapToReconnect;
    } else if (provider.hasError) {
      buttonText = s.reconfigure;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTitleTap,
          child: Row(
            children: [
              AppDeviceImage(
                imageUrl: targetDevice.iconUrl,
                width: 52,
                height: 52,
                borderRadius: 16,
                padding: const EdgeInsets.all(6),
                backgroundColor: AppColors.surfaceGray,
                fallbackAsset: targetDevice.fallbackAsset,
                placeholderIcon: Icons.devices_other_rounded,
                placeholderColor: AppColors.primary,
                placeholderIconSize: 26,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.selectEnterWifiPassword,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (provider.hasError && provider.errorMsg.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.dangerBgSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 16,
                  color: AppColors.dangerBright,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.errorMsg,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.dangerBright,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),

        // SSID 输入框 + 设备扫描选择面板
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.inputBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.wifi_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: ssidController,
                  onChanged: onSsidChanged,
                  decoration: InputDecoration(
                    hintText: s.wifiName,
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (provider.deviceWifiList.isNotEmpty)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    final selected = await WifiPickerSheet.show(
                      context,
                      wifiList: provider.deviceWifiList,
                      currentSsid: ssidController.text,
                    );
                    if (selected != null &&
                        selected.isNotEmpty &&
                        context.mounted) {
                      await onWifiSelected(selected);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.switchWifi,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        PasswordTextField(
          controller: passwordController,
          themeColor: AppColors.primary,
          hintText: s.wifiPasswordHint,
        ),

        if (isAutoFilledPassword) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                size: 13,
                color: AppColors.successDark,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  s.autoFilledPassword,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.successDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 8),

        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onRememberPasswordChanged(!rememberPassword),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: rememberPassword,
                    activeColor: AppColors.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (v) => onRememberPasswordChanged(v ?? true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.rememberWifiPassword,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary.withValues(
                alpha: 0.45,
              ),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: isBusyConnecting
                ? null
                : () async {
                    if (isHardDisconnected) {
                      if (context.mounted) Navigator.pop(context);
                      return;
                    }
                    if (isSoftDisconnected) {
                      await provider.reconnectSilently(isManual: true);
                      return;
                    }
                    final targetSsid = ssidController.text.trim();
                    final pwd = passwordController.text;
                    if (targetSsid.isEmpty || pwd.isEmpty) {
                      context.showAppToast(
                        message: s.enterWifiNamePassword,
                        type: AppToastType.info,
                      );
                      return;
                    }
                    FocusManager.instance.primaryFocus?.unfocus();
                    await provider.startWifiProvisioning(
                      targetSsid,
                      pwd,
                      targetDevice,
                      rememberPassword: rememberPassword,
                    );
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isBusyConnecting) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    buttonText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
