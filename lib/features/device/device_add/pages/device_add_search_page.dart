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
  static const Color _bg = Color(0xFFF7F7FA);
  static const Color _textMain = Color(0xFF222222);
  static const Color _textSub = Color(0xFF8C8C96);

  late final AnimationController _radarCtrl;

  @override
  void initState() {
    super.initState();
    _radarCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceAddProvider>().startSearchDevices();
    });
  }

  @override
  void dispose() {
    _radarCtrl.dispose();
    super.dispose();
  }

  void _showHelpDialog(S s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: const Text(
          "找不到设备？",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
        ),
        content: Text(
          s.noDeviceFoundDesc,
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF555555), height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              "我知道了",
              style: TextStyle(color: _primaryPurple, fontWeight: FontWeight.w700),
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
        title: const Text(
          "添加设备",
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: _textMain),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Color(0xFF666666), size: 21),
            onPressed: () => DeviceAddFilterSheet.show(context, provider),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _buildRadarSection(s, provider),
            Expanded(
              child: provider.discoveredDevices.isEmpty
                  ? _buildEmptyHint(provider)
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
                        return _buildProductGridCard(context, provider, provider.discoveredDevices[index]);
                      },
                    ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 6.h, bottom: 14.h),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showHelpDialog(s),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                  child: Text(
                    "找不到设备？",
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
                      boxShadow: [
                        BoxShadow(
                          color: _primaryPurple.withValues(alpha: 0.16),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      scanning ? Icons.bluetooth_searching_rounded : Icons.refresh_rounded,
                      size: 26.w,
                      color: _primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            scanning
                ? (count > 0 ? "已发现 $count 台附近设备，点击连接" : s.autoSearching)
                : (count > 0 ? "已发现 $count 台设备，点击上方重新扫描" : "扫描已停止，点击上方重新扫描"),
            style: TextStyle(fontSize: 13.sp, color: _textSub, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildRippleCircle(double progress) {
    final double size = 54.w + (58.w * progress);
    final double opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.28;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _primaryPurple.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildEmptyHint(DeviceAddProvider provider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 36.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              provider.isScanning ? "请将设备通电并靠近手机" : "暂未发现附近设备",
              style: TextStyle(fontSize: 14.sp, color: _textSub),
            ),
            if (!provider.isScanning) ...[
              SizedBox(height: 14.h),
              TextButton(
                onPressed: () => provider.startSearchDevices(),
                style: TextButton.styleFrom(
                  foregroundColor: _primaryPurple,
                  backgroundColor: _primaryPurple.withValues(alpha: 0.1),
                  padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                ),
                child: Text(
                  "重新扫描",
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
          errorBuilder: (_, __, ___) => Icon(Icons.devices_other_rounded, color: _primaryPurple, size: 42.w),
        );
      }
      return Icon(Icons.devices_other_rounded, color: _primaryPurple, size: 42.w);
    }

    final netUrl = device.iconUrl;
    return (netUrl != null && netUrl.isNotEmpty)
        ? Image.network(netUrl, fit: BoxFit.contain, errorBuilder: (_, __, ___) => buildFallback())
        : buildFallback();
  }

  Widget _buildProductGridCard(BuildContext context, DeviceAddProvider provider, DiscoveredDevice device) {
    final String shownName = device.displayName.isNotEmpty ? device.displayName : device.name;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () {
          DeviceProvisionSheet.show(context, provider: provider, targetDevice: device);
        },
        child: Container(
          padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF181828).withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(padding: EdgeInsets.all(6.w), child: _buildProductImage(device)),
              ),
              SizedBox(height: 10.h),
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
    );
  }
}
