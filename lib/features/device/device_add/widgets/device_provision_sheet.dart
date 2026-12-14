import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/password_text_field.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../device_add_provider.dart';
import '../models/discovered_device.dart';
import 'provision_diagnostic_log_sheet.dart';
import 'wifi_picker_sheet.dart';

class DeviceProvisionSheet {
  static Future<void> show(
    BuildContext context, {
    required DeviceAddProvider provider,
    required DiscoveredDevice targetDevice,
  }) {
    provider.selectTargetDevice(targetDevice);
    return AppBottomSheet.show<void>(
      context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      adjustForKeyboard: true,
      builder: (_) => ChangeNotifierProvider<DeviceAddProvider>.value(
        value: provider,
        child: _DeviceProvisionSheetBody(targetDevice: targetDevice),
      ),
    );
  }
}

class _DeviceProvisionSheetBody extends StatefulWidget {
  final DiscoveredDevice targetDevice;

  const _DeviceProvisionSheetBody({required this.targetDevice});

  @override
  State<_DeviceProvisionSheetBody> createState() => _DeviceProvisionSheetBodyState();
}

class _DeviceProvisionSheetBodyState extends State<_DeviceProvisionSheetBody> {
  late DeviceAddProvider _provider;
  final TextEditingController _ssidCtrl = TextEditingController();
  final TextEditingController _pwdCtrl = TextEditingController();

  bool _rememberPassword = true;
  bool _isAutoFilledPwd = false;
  bool _isProgrammaticPwdSet = false;
  bool _hasRefreshedDeviceList = false;

  Timer? _ssidDebounceTimer;
  int _titleTapCount = 0;
  DateTime? _lastTitleTapAt;

  @override
  void initState() {
    super.initState();
    _provider = context.read<DeviceAddProvider>();
    _provider.addListener(_onProviderChanged);

    _pwdCtrl.addListener(() {
      if (!_isProgrammaticPwdSet && _isAutoFilledPwd && mounted) {
        setState(() => _isAutoFilledPwd = false);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      unawaited(_prefillPhoneWifi());
      await _provider.prepareAndFetchWifi(widget.targetDevice);
      if (!mounted) return;
      if (_ssidCtrl.text.isEmpty && _provider.deviceWifiList.isNotEmpty) {
        final firstSsid = _provider.deviceWifiList.first['ssid']?.toString() ?? '';
        if (firstSsid.isNotEmpty) {
          _ssidCtrl.text = firstSsid;
          await _tryAutoFillPassword(firstSsid);
        }
      }
    });
  }

  void _onProviderChanged() {
    if (_provider.configStep == 4 && !_hasRefreshedDeviceList && mounted) {
      _hasRefreshedDeviceList = true;
      context.read<DeviceProvider>().fetchDevices();
    }
  }

  Future<void> _prefillPhoneWifi() async {
    try {
      final info = NetworkInfo();
      final String? wifiName = await info.getWifiName();
      if (!mounted) return;
      if (wifiName != null && wifiName.isNotEmpty && wifiName != '<unknown ssid>') {
        final cleaned = wifiName.replaceAll('"', '').trim();
        if (cleaned.isNotEmpty && _ssidCtrl.text.isEmpty) {
          _ssidCtrl.text = cleaned;
          await _tryAutoFillPassword(cleaned);
        }
      }
    } catch (_) {}
  }

  Future<void> _tryAutoFillPassword(String ssid) async {
    final targetSsid = ssid.trim();
    if (targetSsid.isEmpty) {
      if (_isAutoFilledPwd && mounted) {
        _isProgrammaticPwdSet = true;
        _pwdCtrl.clear();
        _isProgrammaticPwdSet = false;
        setState(() => _isAutoFilledPwd = false);
      }
      return;
    }

    final saved = await _provider.getSavedWifiPassword(targetSsid);
    if (!mounted || _ssidCtrl.text.trim() != targetSsid) return;

    if (saved != null && saved.isNotEmpty) {
      _isProgrammaticPwdSet = true;
      _pwdCtrl.text = saved;
      _isProgrammaticPwdSet = false;
      setState(() => _isAutoFilledPwd = true);
    } else if (_isAutoFilledPwd) {
      _isProgrammaticPwdSet = true;
      _pwdCtrl.clear();
      _isProgrammaticPwdSet = false;
      setState(() => _isAutoFilledPwd = false);
    }
  }

  void _handleTitleTap() {
    final now = DateTime.now();
    if (_lastTitleTapAt == null || now.difference(_lastTitleTapAt!) > const Duration(seconds: 2)) {
      _titleTapCount = 1;
    } else {
      _titleTapCount++;
    }
    _lastTitleTapAt = now;

    if (_titleTapCount >= 5) {
      _titleTapCount = 0;
      ProvisionDiagnosticLogSheet.show(context, provider: _provider);
    }
  }

  Future<void> _handleRequestClose() async {
    final s = S.of(context)!;
    final bool isProvisioning = _provider.configStep > 0 && _provider.configStep < 4;
    if (!isProvisioning) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final shouldContinue = await context.showAppDialog(
      title: s.abortProvisionTitle,
      content: s.abortProvisionContent,
      cancelText: s.confirmExit,
      confirmText: s.continueProvision,
    );
    if (shouldContinue == false && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _ssidDebounceTimer?.cancel();
    _ssidCtrl.dispose();
    _pwdCtrl.dispose();
    _provider.removeListener(_onProviderChanged);
    if (_provider.configStep == 4) {
      unawaited(_provider.disconnectAfterProvisioning());
    } else {
      _provider.resetStateForRescan();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final provider = context.watch<DeviceAddProvider>();
    final bool isProvisioning = provider.configStep > 0 && provider.configStep < 4;
    final bool isSuccess = provider.configStep == 4 && provider.boundDeviceId != null;

    return PopScope(
      canPop: !isProvisioning,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isProvisioning) {
          _handleRequestClose();
        }
      },
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isSuccess)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: _handleRequestClose,
                  icon: const Icon(Icons.close_rounded, size: 22, color: AppColors.textMuted),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: isSuccess
                  ? _buildSuccessContent(context, provider)
                  : (isProvisioning
                        ? _buildProvisioningContent(s, provider)
                        : _buildWifiFormContent(context, s, provider)),
            ),
          ],
        ),
      ),
    );
  }

  /// 状态 1：产品图 + 设备名 + 极简 Wi-Fi 表单（连接状态收敛至主按钮）
  Widget _buildWifiFormContent(BuildContext context, S s, DeviceAddProvider provider) {
    final String displayName = widget.targetDevice.displayName.isNotEmpty
        ? widget.targetDevice.displayName
        : widget.targetDevice.name;

    final bool isHardDisconnected = provider.hasError && provider.errorMsg == DeviceAddProvider.kBleDisconnectedPrompt;
    final bool isSoftDisconnected =
        provider.configStep == 0 && !provider.isFetchingWifi && !provider.isReconnecting && !provider.isBleConnected;
    final bool isBusyConnecting = (provider.isFetchingWifi || provider.isReconnecting) && !isHardDisconnected;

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
      key: const ValueKey('wifi_form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _handleTitleTap,
          child: Row(
            children: [
              AppDeviceImage(
                imageUrl: widget.targetDevice.iconUrl,
                width: 52,
                height: 52,
                borderRadius: 16,
                padding: const EdgeInsets.all(6),
                backgroundColor: AppColors.surfaceGray,
                fallbackAsset: widget.targetDevice.fallbackAsset,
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
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(s.selectEnterWifiPassword, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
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
            decoration: BoxDecoration(color: AppColors.dangerBgSoft, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 16, color: AppColors.dangerBright),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.errorMsg,
                    style: const TextStyle(fontSize: 12, color: AppColors.dangerBright, fontWeight: FontWeight.w600),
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
          decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.wifi_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _ssidCtrl,
                  onChanged: (val) {
                    _ssidDebounceTimer?.cancel();
                    _ssidDebounceTimer = Timer(const Duration(milliseconds: 300), () {
                      _tryAutoFillPassword(val);
                    });
                  },
                  decoration: InputDecoration(hintText: s.wifiName, border: InputBorder.none),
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
                      currentSsid: _ssidCtrl.text,
                    );
                    if (selected != null && selected.isNotEmpty && mounted) {
                      _ssidDebounceTimer?.cancel();
                      _ssidCtrl.text = selected;
                      await _tryAutoFillPassword(selected);
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.switchWifi,
                          style: const TextStyle(fontSize: 12.5, color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        PasswordTextField(controller: _pwdCtrl, themeColor: AppColors.primary, hintText: s.wifiPasswordHint),

        if (_isAutoFilledPwd) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, size: 13, color: AppColors.successDark),
              const SizedBox(width: 4),
              Text(
                s.autoFilledPassword,
                style: const TextStyle(fontSize: 11.5, color: AppColors.successDark, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],

        const SizedBox(height: 8),

        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _rememberPassword = !_rememberPassword),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _rememberPassword,
                    activeColor: AppColors.primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    onChanged: (v) => setState(() => _rememberPassword = v ?? true),
                  ),
                ),
                const SizedBox(width: 8),
                Text(s.rememberWifiPassword, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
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
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    final targetSsid = _ssidCtrl.text.trim();
                    final pwd = _pwdCtrl.text;
                    if (targetSsid.isEmpty || pwd.isEmpty) {
                      context.showAppToast(message: s.enterWifiNamePassword, type: AppToastType.info);
                      return;
                    }
                    FocusManager.instance.primaryFocus?.unfocus();
                    await provider.startWifiProvisioning(
                      targetSsid,
                      pwd,
                      widget.targetDevice,
                      rememberPassword: _rememberPassword,
                    );
                  },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isBusyConnecting) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  buttonText,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 状态 2：居中产品图 + 外圈丝滑缓动进度环 + 单行阶段文案
  Widget _buildProvisioningContent(S s, DeviceAddProvider provider) {
    final double targetProgress = provider.progress.clamp(0.08, 0.99);
    String stageText = s.configStep1;
    if (provider.configStep == 2) {
      stageText = s.configStep2;
    } else if (provider.configStep >= 3) {
      stageText = s.configStep3;
    }

    return Padding(
      key: const ValueKey('provisioning'),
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
                onTap: _handleTitleTap,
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
                        imageUrl: widget.targetDevice.iconUrl,
                        width: 96,
                        height: 96,
                        borderRadius: 48,
                        padding: const EdgeInsets.all(14),
                        backgroundColor: AppColors.surfaceGray,
                        fallbackAsset: widget.targetDevice.fallbackAsset,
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

  /// 状态 3：绿色对勾 + 进入设备/完成
  Widget _buildSuccessContent(BuildContext context, DeviceAddProvider provider) {
    final s = S.of(context)!;
    final String displayName = widget.targetDevice.displayName.isNotEmpty
        ? widget.targetDevice.displayName
        : widget.targetDevice.name;
    final String deviceId = provider.boundDeviceId ?? '';
    final String productId = provider.boundProductId ?? '';

    return Column(
      key: const ValueKey('success'),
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
              if (deviceId.isNotEmpty) {
                router.push(AppRoutes.deviceManagerPath(deviceId, productId: productId));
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
