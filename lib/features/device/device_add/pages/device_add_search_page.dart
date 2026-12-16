import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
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

  Future<void> _showHelpDialog(DeviceAddProvider provider) async {
    final s = S.of(context)!;
    final steps = [s.deviceHelpStep1, s.deviceHelpStep2, s.deviceHelpStep3];
    final shouldRescan = await context.showAppDialog(
      title: s.cantFindDevice,
      contentWidget: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(steps.length, (index) {
          return Padding(
            padding: EdgeInsets.only(bottom: index == steps.length - 1 ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 1),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.12), shape: BoxShape.circle),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    steps[index],
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.45),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
      cancelText: s.iUnderstand,
      confirmText: s.rescan,
    );
    if (shouldRescan == true && mounted) {
      provider.startSearchDevices();
    }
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
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        backgroundColor: AppColors.pageBg,
        foregroundColor: AppColors.textPrimary,
        fallbackRoute: AppRoutes.tabDevice,
        titleWidget: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _handleTitleTap(provider),
          child: Text(
            s.addDevice,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: provider.discoveredDevices.length,
                      itemBuilder: (context, index) {
                        return _buildProductGridCard(provider, provider.discoveredDevices[index]);
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 14),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _showHelpDialog(provider),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    s.cantFindDevice,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, fontWeight: FontWeight.w500),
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
    final bool hasBleError =
        (provider.isBluetoothOff || (provider.hasError && provider.errorMsg.isNotEmpty)) && !scanning;

    String statusText;
    if (provider.isBluetoothOff) {
      statusText = s.bleTurnedOff;
    } else if (hasBleError) {
      statusText = provider.errorMsg;
    } else if (scanning) {
      statusText = count > 0 ? s.discoveredNearbyDevices(count) : s.autoSearching;
    } else {
      statusText = count > 0 ? s.discoveredDevicesRescan(count) : s.scanStoppedRescan;
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 18),
      child: Column(
        children: [
          GestureDetector(
            onTap: scanning ? null : () => provider.startSearchDevices(),
            child: SizedBox(
              width: 112,
              height: 112,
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
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderLight, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: (hasBleError ? AppColors.dangerBright : AppColors.primary).withValues(alpha: 0.14),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      hasBleError
                          ? Icons.bluetooth_disabled_rounded
                          : (scanning ? Icons.bluetooth_searching_rounded : Icons.refresh_rounded),
                      size: 26,
                      color: hasBleError ? AppColors.dangerBright : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 13,
              color: hasBleError ? AppColors.dangerBright : AppColors.textMuted,
              fontWeight: hasBleError ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRippleCircle(double progress) {
    final double size = 54 + (58 * progress);
    final double opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.26;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildEmptyOrErrorState(DeviceAddProvider provider) {
    final s = S.of(context)!;
    final bool hasBleError =
        (provider.isBluetoothOff || (provider.hasError && provider.errorMsg.isNotEmpty)) && !provider.isScanning;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasBleError
                  ? s.enableBluetoothPermission
                  : (provider.isScanning ? s.powerOnDeviceNearby : s.noNearbyDevice),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: AppColors.textMuted, height: 1.5),
            ),
            if (!provider.isScanning) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => provider.startSearchDevices(),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: Text(
                  hasBleError ? s.redetect : s.rescan,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProductGridCard(DeviceAddProvider provider, DiscoveredDevice device) {
    final String shownName = device.displayName.isNotEmpty ? device.displayName : device.name;

    return AppCard(
      borderRadius: 20,
      borderColor: AppColors.borderLight,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      onTap: () => _openProvisionSheet(provider, device),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final size = constraints.biggest.shortestSide;
                    return AppDeviceImage(
                      imageUrl: device.iconUrl,
                      width: size,
                      height: size,
                      borderRadius: size / 2,
                      padding: const EdgeInsets.all(10),
                      backgroundColor: AppColors.surfaceGray,
                      fallbackAsset: device.fallbackAsset,
                      placeholderIcon: Icons.devices_other_rounded,
                      placeholderColor: AppColors.primary,
                      placeholderIconSize: 38,
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            shownName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
