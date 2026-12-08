import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/constants/dimens.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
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
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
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
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _textMain = Color(0xFF222222);
  static const Color _textSub = Color(0xFF8C8C96);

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

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          s.abortProvisionTitle,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
        ),
        content: Text(s.abortProvisionContent, style: const TextStyle(fontSize: 14, color: _textSub, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              s.continueProvision,
              style: const TextStyle(color: _primaryPurple, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirmExit, style: TextStyle(color: Colors.grey.shade600)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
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

  Widget _buildProductImage({double size = 44}) {
    Widget buildFallback() {
      if (widget.targetDevice.fallbackAsset.isNotEmpty) {
        return Image.asset(
          widget.targetDevice.fallbackAsset,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(Icons.devices_other_rounded, color: _primaryPurple, size: size * 0.65),
        );
      }
      return Icon(Icons.devices_other_rounded, color: _primaryPurple, size: size * 0.65);
    }

    final netUrl = widget.targetDevice.iconUrl;
    return (netUrl != null && netUrl.isNotEmpty)
        ? Image.network(
            netUrl,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => buildFallback(),
          )
        : buildFallback();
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
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(Dimens.pagePadding, 12.h, Dimens.pagePadding, 20.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E2EA),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (!isSuccess)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: _handleRequestClose,
                        icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF9999A6)),
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.w),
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
          ),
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
              Container(
                width: 52.w,
                height: 52.w,
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(color: const Color(0xFFF6F6FA), borderRadius: BorderRadius.circular(16.r)),
                child: _buildProductImage(size: 40.w),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17.sp, fontWeight: FontWeight.w800, color: _textMain),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      s.selectEnterWifiPassword,
                      style: TextStyle(fontSize: 12.5.sp, color: _textSub),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        if (provider.hasError && provider.errorMsg.isNotEmpty) ...[
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
            decoration: BoxDecoration(color: const Color(0xFFFFF2F2), borderRadius: BorderRadius.circular(12.r)),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFFF5A5F)),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    provider.errorMsg,
                    style: TextStyle(fontSize: 12.sp, color: const Color(0xFFFF5A5F), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],

        SizedBox(height: 20.h),

        // SSID 输入框 + 设备扫描选择面板
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(color: const Color(0xFFF5F5F9), borderRadius: BorderRadius.circular(14.r)),
          child: Row(
            children: [
              const Icon(Icons.wifi_rounded, size: 18, color: _primaryPurple),
              SizedBox(width: 10.w),
              Expanded(
                child: TextField(
                  controller: _ssidCtrl,
                  onChanged: (val) {
                    _ssidDebounceTimer?.cancel();
                    _ssidDebounceTimer = Timer(const Duration(milliseconds: 300), () {
                      _tryAutoFillPassword(val);
                    });
                  },
                  decoration: const InputDecoration(hintText: "Wi-Fi 名称", border: InputBorder.none),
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
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.switchWifi,
                          style: TextStyle(fontSize: 12.5.sp, color: _primaryPurple, fontWeight: FontWeight.w600),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, size: 18.w, color: _primaryPurple),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        PasswordTextField(controller: _pwdCtrl, themeColor: _primaryPurple, hintText: s.wifiPasswordHint),

        if (_isAutoFilledPwd) ...[
          SizedBox(height: 6.h),
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, size: 13, color: Color(0xFF6BA832)),
              SizedBox(width: 4.w),
              Text(
                s.autoFilledPassword,
                style: TextStyle(fontSize: 11.5.sp, color: const Color(0xFF6BA832), fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],

        SizedBox(height: 8.h),

        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _rememberPassword = !_rememberPassword),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Row(
              children: [
                SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: Checkbox(
                    value: _rememberPassword,
                    activeColor: _primaryPurple,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                    onChanged: (v) => setState(() => _rememberPassword = v ?? true),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  s.rememberWifiPassword,
                  style: TextStyle(fontSize: 12.5.sp, color: _textSub),
                ),
              ],
            ),
          ),
        ),

        SizedBox(height: 22.h),

        SizedBox(
          height: 50.h,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryPurple,
              disabledBackgroundColor: _primaryPurple.withValues(alpha: 0.45),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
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
                  SizedBox(
                    width: 16.w,
                    height: 16.w,
                    child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  SizedBox(width: 8.w),
                ],
                Text(
                  buttonText,
                  style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.w700, color: Colors.white),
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
      padding: EdgeInsets.symmetric(vertical: 16.h),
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
                  width: 136.w,
                  height: 136.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 136.w,
                        height: 136.w,
                        child: CircularProgressIndicator(
                          value: animatedValue,
                          strokeWidth: 4.5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: const Color(0xFFEEEFF5),
                          valueColor: const AlwaysStoppedAnimation<Color>(_primaryPurple),
                        ),
                      ),
                      Container(
                        width: 96.w,
                        height: 96.w,
                        padding: EdgeInsets.all(14.w),
                        decoration: const BoxDecoration(color: Color(0xFFF7F7FA), shape: BoxShape.circle),
                        child: _buildProductImage(size: 64.w),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                "$stageText  $percent%",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700, color: _textMain),
              ),
              SizedBox(height: 8.h),
              Text(
                s.keepPhoneNearDevice,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5.sp, color: _textSub),
              ),
              SizedBox(height: 12.h),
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
        SizedBox(height: 6.h),
        Center(
          child: Container(
            width: 84.w,
            height: 84.w,
            decoration: const BoxDecoration(color: Color(0xFFEEF7E6), shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 42.w, color: const Color(0xFF6BA832)),
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          s.addSuccess,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 19.sp, fontWeight: FontWeight.w800, color: _textMain),
        ),
        SizedBox(height: 6.h),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5.sp, color: _textSub),
        ),
        SizedBox(height: 28.h),
        SizedBox(
          height: 50.h,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryPurple,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            ),
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.go(AppRoutes.tabDevice);
              if (deviceId.isNotEmpty) {
                router.push(AppRoutes.deviceManagerPath(deviceId, productId: productId));
              }
            },
            child: Text(
              s.enterDevice,
              style: TextStyle(fontSize: 15.5.sp, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        SizedBox(
          height: 44.h,
          child: TextButton(
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.go(AppRoutes.tabDevice);
            },
            child: Text(
              s.done,
              style: TextStyle(fontSize: 14.5.sp, color: _textSub, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
