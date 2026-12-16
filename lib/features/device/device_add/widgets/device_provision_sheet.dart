import 'dart:async';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import '../device_add_provider.dart';
import '../models/discovered_device.dart';
import '../models/provision_state.dart';
import 'provision_diagnostic_log_sheet.dart';
import 'provision_progress_view.dart';
import 'provision_success_view.dart';
import 'provision_wifi_form_view.dart';

/// 蓝牙设备配网底部弹窗（协调三态视图、Wi-Fi 预填/密码记忆、诊断日志与中断确认）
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
  /// 单次 App 生命周期内最多主动询问一次定位权限，用于读取手机当前 Wi-Fi 名称
  static bool _hasRequestedLocationForWifi = false;

  late DeviceAddProvider _provider;
  final TextEditingController _ssidCtrl = TextEditingController();
  final TextEditingController _pwdCtrl = TextEditingController();

  bool _rememberPassword = true;
  bool _isAutoFilledPwd = false;
  bool _isProgrammaticPwdSet = false;
  bool _hasRefreshedDeviceList = false;
  bool _hasPrefilledFromDeviceList = false;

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
    });
  }

  void _onProviderChanged() {
    if (!mounted) return;

    // 1. 配网成功时自动刷新首页设备列表
    if (_provider.phase == ProvisionPhase.succeeded && !_hasRefreshedDeviceList) {
      _hasRefreshedDeviceList = true;
      context.read<DeviceProvider>().fetchDevices();
    }

    // 2. 设备后台 Wi-Fi 列表返回时，若输入框仍为空则自动填入信号最强的一项
    if (!_hasPrefilledFromDeviceList &&
        _ssidCtrl.text.trim().isEmpty &&
        _provider.wifiListState == WifiListFetchState.loaded &&
        _provider.deviceWifiList.isNotEmpty) {
      _hasPrefilledFromDeviceList = true;
      final firstSsid = _provider.deviceWifiList.first['ssid']?.toString().trim() ?? '';
      if (firstSsid.isNotEmpty) {
        _ssidCtrl.text = firstSsid;
        unawaited(_tryAutoFillPassword(firstSsid));
      }
    }
  }

  /// 读取手机当前已连接的 Wi-Fi 名称（按需请求定位权限，拒绝时静默降级不打扰用户）
  Future<void> _prefillPhoneWifi() async {
    try {
      var status = await Permission.locationWhenInUse.status;
      if (status.isDenied && !_hasRequestedLocationForWifi) {
        _hasRequestedLocationForWifi = true;
        status = await Permission.locationWhenInUse.request();
      }
      if (!mounted || !status.isGranted) return;

      final info = NetworkInfo();
      final String? wifiName = await info.getWifiName();
      if (!mounted) return;
      if (wifiName != null && wifiName.isNotEmpty && wifiName != '<unknown ssid>') {
        final cleaned = wifiName.replaceAll('"', '').trim();
        if (cleaned.isNotEmpty && _ssidCtrl.text.trim().isEmpty) {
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

  void _handleSsidChanged(String val) {
    _ssidDebounceTimer?.cancel();
    _ssidDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      _tryAutoFillPassword(val);
    });
  }

  Future<void> _handleWifiSelected(String selectedSsid) async {
    _ssidDebounceTimer?.cancel();
    _ssidCtrl.text = selectedSsid;
    await _tryAutoFillPassword(selectedSsid);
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
    if (!_provider.isProvisioning) {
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
    if (_provider.phase == ProvisionPhase.succeeded) {
      unawaited(_provider.disconnectAfterProvisioning());
    } else {
      _provider.resetStateForRescan();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeviceAddProvider>();
    final bool isProvisioning = provider.isProvisioning;
    final bool isSuccess = provider.phase == ProvisionPhase.succeeded && provider.boundDeviceId != null;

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
                  ? ProvisionSuccessView(
                      key: const ValueKey('success'),
                      targetDevice: widget.targetDevice,
                      boundDeviceId: provider.boundDeviceId ?? '',
                      boundProductId: provider.boundProductId ?? '',
                    )
                  : (isProvisioning
                        ? ProvisionProgressView(
                            key: const ValueKey('provisioning'),
                            targetDevice: widget.targetDevice,
                            progress: provider.progress,
                            phase: provider.phase,
                            onTitleTap: _handleTitleTap,
                          )
                        : ProvisionWifiFormView(
                            key: const ValueKey('wifi_form'),
                            targetDevice: widget.targetDevice,
                            provider: provider,
                            ssidController: _ssidCtrl,
                            passwordController: _pwdCtrl,
                            isAutoFilledPassword: _isAutoFilledPwd,
                            rememberPassword: _rememberPassword,
                            onTitleTap: _handleTitleTap,
                            onSsidChanged: _handleSsidChanged,
                            onWifiSelected: _handleWifiSelected,
                            onRememberPasswordChanged: (val) => setState(() => _rememberPassword = val),
                          )),
            ),
          ],
        ),
      ),
    );
  }
}
