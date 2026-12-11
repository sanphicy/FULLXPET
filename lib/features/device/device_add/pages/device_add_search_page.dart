import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/constants/dimens.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/features/device/device_add/device_add_provider.dart';
import 'package:fullxpet/features/device/device_add/widgets/device_add_filter_sheet.dart';
import 'package:fullxpet/routes/app_router.dart';
import '../models/discovered_device.dart';
import '../widgets/device_provision_sheet.dart';

class DeviceAddSearchPage extends StatefulWidget {
  const DeviceAddSearchPage({super.key});

  @override
  State<DeviceAddSearchPage> createState() => _DeviceAddSearchPageState();
}

class _DeviceAddSearchPageState extends State<DeviceAddSearchPage> with SingleTickerProviderStateMixin {
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _bg = Color(0xFFF6F7FB);
  static const Color _textMain = Color(0xFF222222);
  static const Color _textSub = Color(0xFF8C8C96);

  late final AnimationController _radarCtrl;
  bool _isProvisionSheetOpen = false;

  // 研发 5 连击顶部标题呼出过滤设置，避免普通用户误改关键字
  int _titleTapCount = 0;
  DateTime? _lastTitleTapAt;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DeviceAddProvider>().startSearchDevices();
    });
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    super.dispose();
  }

  void _handleTitleTap(DeviceAddProvider provider) {
    final now = DateTime.now();
    if (_lastTitleTapAt == null || now.difference(_lastTitleTapAt!) > const Duration(seconds: 2)) {
      _titleTapCount = 1;
    } else {
      _titleTapCount++;
    }
    _lastTitleTapAt = now;

    if (_titleTapCount >= 5) {
      _titleTapCount = 0;
      DeviceAddFilterSheet.show(context, provider);
    }
  }

  Future<void> _openProvisionSheet(DeviceAddProvider provider, DiscoveredDevice device) async {
    if (_isProvisionSheetOpen) return;
    _isProvisionSheetOpen = true;
    try {
      await DeviceProvisionSheet.show(context, provider: provider, targetDevice: device);
    } finally {
      _isProvisionSheetOpen = false;
    }
  }

  void _showHelpDialog(DeviceAddProvider provider) {
    final s = S.of(context)!;
    final steps = [s.deviceHelpStep1, s.deviceHelpStep2, s.deviceHelpStep3];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          s.cantFindDevice,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(steps.length, (index) {
            return Padding(
              padding: EdgeInsets.only(bottom: index == steps.length - 1 ? 0 : 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20.w,
                    height: 20.w,
                    margin: EdgeInsets.only(top: 1.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: _primaryPurple.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: _primaryPurple),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      steps[index],
                      style: TextStyle(fontSize: 13.5.sp, color: const Color(0xFF555555), height: 1.45),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.iUnderstand, style: TextStyle(color: Colors.grey.shade600)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.startSearchDevices();
            },
            child: Text(
              s.rescan,
              style: const TextStyle(color: _primaryPurple, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final provider = context.watch<DeviceAddProvider>();

    if (provider.isScanning && !_radarCtrl.isAnimating) {
      _radarCtrl.repeat();
    } else if (!provider.isScanning && _radarCtrl.isAnimating) {
      _radarCtrl.stop();
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _bg,
        centerTitle: true,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _handleTitleTap(provider),
          child: Text(
            s.addDevice,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
          ),
        ),
        leading: BackButton(
          color: _textMain,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.tabDevice);
            }
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildRadarSection(s, provider),
            Expanded(
              child: provider.discoveredDevices.isEmpty
                  ? _buildEmptyOrErrorState(provider)
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(Dimens.pagePadding, 4.h, Dimens.pagePadding, 16.h),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12.h,
                        crossAxisSpacing: 12.w,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: provider.discoveredDevices.length,
                      itemBuilder: (context, index) {
                        return _buildProductGridCard(provider, provider.discoveredDevices[index]);
                      },
                    ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 6.h, bottom: 14.h),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showHelpDialog(provider),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                  child: Text(
                    s.cantFindDevice,
                    style: TextStyle(fontSize: 12.5.sp, color: _textSub, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadarSection(S s, DeviceAddProvider provider) {
    final bool scanning = provider.isScanning;
    final int count = provider.discoveredDevices.length;
    final bool hasBleError = provider.hasError && provider.errorMsg.isNotEmpty && !scanning;

    String statusText;
    if (hasBleError) {
      statusText = provider.errorMsg;
    } else if (scanning) {
      statusText = count > 0 ? s.discoveredNearbyDevices(count) : s.autoSearching;
    } else {
      statusText = count > 0 ? s.discoveredDevicesRescan(count) : s.scanStoppedRescan;
    }

    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 18.h),
      child: Column(
        children: [
          GestureDetector(
            onTap: scanning ? null : () => provider.startSearchDevices(),
            child: SizedBox(
              width: 112.w,
              height: 112.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (scanning)
                    AnimatedBuilder(
                      animation: _radarCtrl,
                      builder: (_, __) => Stack(
                        alignment: Alignment.center,
                        children: [
                          _buildRippleCircle(_radarCtrl.value),
                          _buildRippleCircle((_radarCtrl.value + 0.5) % 1.0),
                        ],
                      ),
                    ),
                  Container(
                    width: 54.w,
                    height: 54.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFEDEEF4), width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: (hasBleError ? Colors.redAccent : _primaryPurple).withValues(alpha: 0.14),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      hasBleError
                          ? Icons.bluetooth_disabled_rounded
                          : (scanning ? Icons.bluetooth_searching_rounded : Icons.refresh_rounded),
                      size: 26.w,
                      color: hasBleError ? const Color(0xFFFF5A5F) : _primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 13.sp,
              color: hasBleError ? const Color(0xFFFF5A5F) : _textSub,
              fontWeight: hasBleError ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRippleCircle(double progress) {
    final double size = 54.w + (58.w * progress);
    final double opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.26;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _primaryPurple.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildEmptyOrErrorState(DeviceAddProvider provider) {
    final s = S.of(context)!;
    final bool hasBleError = provider.hasError && provider.errorMsg.isNotEmpty && !provider.isScanning;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 36.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasBleError
                  ? s.enableBluetoothPermission
                  : (provider.isScanning ? s.powerOnDeviceNearby : s.noNearbyDevice),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5.sp, color: _textSub, height: 1.5),
            ),
            if (!provider.isScanning) ...[
              SizedBox(height: 16.h),
              TextButton(
                onPressed: () => provider.startSearchDevices(),
                style: TextButton.styleFrom(
                  foregroundColor: _primaryPurple,
                  backgroundColor: _primaryPurple.withValues(alpha: 0.1),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 9.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                ),
                child: Text(
                  hasBleError ? s.redetect : s.rescan,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(DiscoveredDevice device) {
    Widget buildFallback() {
      if (device.fallbackAsset.isNotEmpty) {
        return Image.asset(
          device.fallbackAsset,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(Icons.devices_other_rounded, color: _primaryPurple, size: 38.w),
        );
      }
      return Icon(Icons.devices_other_rounded, color: _primaryPurple, size: 38.w);
    }

    final netUrl = device.iconUrl;
    return (netUrl != null && netUrl.isNotEmpty)
        ? Image.network(netUrl, fit: BoxFit.contain, errorBuilder: (_, __, ___) => buildFallback())
        : buildFallback();
  }

  Widget _buildProductGridCard(DeviceAddProvider provider, DiscoveredDevice device) {
    final String shownName = device.displayName.isNotEmpty ? device.displayName : device.name;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFEDEEF4), width: 1),
        boxShadow: [
          BoxShadow(color: const Color(0xFF181828).withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProvisionSheet(provider, device),
          child: Padding(
            padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 14.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: const BoxDecoration(color: Color(0xFFF6F6FB), shape: BoxShape.circle),
                        child: _buildProductImage(device),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  shownName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w700, color: _textMain),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
