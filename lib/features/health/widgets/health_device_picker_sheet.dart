import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/features/device/constants/product_constants.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';

class HealthDevicePickerSheet extends StatefulWidget {
  final List<DeviceItemDto> devices;
  final String selectedDeviceId;
  final DeviceProvider deviceProvider;
  final ValueChanged<DeviceItemDto> onSelected;

  const HealthDevicePickerSheet({
    super.key,
    required this.devices,
    required this.selectedDeviceId,
    required this.deviceProvider,
    required this.onSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required List<DeviceItemDto> devices,
    required String selectedDeviceId,
    required DeviceProvider deviceProvider,
    required ValueChanged<DeviceItemDto> onSelected,
  }) {
    return AppBottomSheet.show<void>(
      context,
      useRootNavigator: true,
      maxHeightFactor: 0.68,
      builder: (_) => HealthDevicePickerSheet(
        devices: devices,
        selectedDeviceId: selectedDeviceId,
        deviceProvider: deviceProvider,
        onSelected: onSelected,
      ),
    );
  }

  @override
  State<HealthDevicePickerSheet> createState() => _HealthDevicePickerSheetState();
}

class _HealthDevicePickerSheetState extends State<HealthDevicePickerSheet> {
  String _filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final litterCount = widget.devices.where((d) => ProductConstants.isLitterBox(d.productId)).length;
    final feederCount = widget.devices.where((d) => ProductConstants.isFeeder(d.productId)).length;
    final showFilter = litterCount > 0 && feederCount > 0;

    final filtered = widget.devices.where((d) {
      if (_filter == 'LITTER') return ProductConstants.isLitterBox(d.productId);
      if (_filter == 'FEEDER') return ProductConstants.isFeeder(d.productId);
      return true;
    }).toList();

    filtered.sort((a, b) {
      final aSel = a.deviceId == widget.selectedDeviceId ? 1 : 0;
      final bSel = b.deviceId == widget.selectedDeviceId ? 1 : 0;
      return bSel.compareTo(aSel);
    });

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 12, 8),
          child: Row(
            children: [
              Text(
                s.switchDevice,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppColors.pillGray, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  s.totalDevices(widget.devices.length),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        if (showFilter)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                _buildFilterChip('ALL', s.allDevicesCount(widget.devices.length)),
                const SizedBox(width: 8),
                _buildFilterChip('LITTER', s.litterBoxFilter(litterCount)),
                const SizedBox(width: 8),
                _buildFilterChip('FEEDER', s.feederFilter(feederCount)),
              ],
            ),
          ),
        const Divider(height: 1, color: AppColors.divider),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, index) => _buildDeviceTile(s, filtered[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _filter == key;
    return GestureDetector(
      onTap: () => setState(() => _filter = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.pageBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceTile(S s, DeviceItemDto dev) {
    final isSelected = dev.deviceId == widget.selectedDeviceId;
    final isFeeder = ProductConstants.isFeeder(dev.productId);
    final name = dev.nickname.isNotEmpty ? dev.nickname : s.smartDevice;
    final modelName = widget.deviceProvider.resolveProductName(dev);
    final subtitle = modelName.isNotEmpty ? modelName : (isFeeder ? s.smartFeeder : s.smartLitterBox);
    final imageUrl = widget.deviceProvider.resolveImageUrl(dev);

    return GestureDetector(
      onTap: () {
        widget.onSelected(dev);
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.pillGray, width: isSelected ? 1.4 : 1),
        ),
        child: Opacity(
          opacity: (dev.online || isSelected) ? 1.0 : 0.72,
          child: Row(
            children: [
              AppDeviceImage(
                imageUrl: imageUrl,
                width: 44,
                height: 44,
                borderRadius: 12,
                padding: const EdgeInsets.all(4),
                backgroundColor: isSelected ? AppColors.cardBg : AppColors.pageBg,
                placeholderIcon: Icons.devices_other_rounded,
                placeholderColor: AppColors.textHint,
                placeholderIconSize: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? AppColors.primary : AppColors.textMain,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              s.current,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textHint),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: dev.online ? AppColors.onlineBg : AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: dev.online ? AppColors.online : AppColors.offline,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dev.online ? s.online : s.offline,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: dev.online ? AppColors.online : AppColors.offline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
