import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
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
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.68),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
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
  static const Color _primaryPurple = AppTheme.primaryPurple;
  static const Color _primaryLight = Color(0xFFF3F0FF);
  static const Color _bgPage = Color(0xFFF9F9FC);
  static const Color _pillGray = Color(0xFFF0EFF5);
  static const Color _onlineColor = Color(0xFF8CC152);
  static const Color _offlineColor = Color(0xFFF39191);
  static const Color _textMain = Color(0xFF333333);
  static const Color _textSub = Color(0xFF666666);
  static const Color _textMuted = Color(0xFF999999);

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

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 12, 8),
            child: Row(
              children: [
                Text(
                  s.switchDevice,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: _textMain),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: _pillGray, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    s.totalDevices(widget.devices.length),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _textSub),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20, color: _textSub),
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
          const Divider(height: 1, color: _pillGray),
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
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final selected = _filter == key;
    return GestureDetector(
      onTap: () => setState(() => _filter = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: selected ? _primaryPurple : _bgPage, borderRadius: BorderRadius.circular(16)),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : _textSub,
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
          color: isSelected ? _primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? _primaryPurple : _pillGray, width: isSelected ? 1.4 : 1),
        ),
        child: Opacity(
          opacity: (dev.online || isSelected) ? 1.0 : 0.72,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : _bgPage,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.devices_other_rounded, size: 20, color: _textMuted),
                      )
                    : const Icon(Icons.devices_other_rounded, size: 20, color: _textMuted),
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
                              color: isSelected ? _primaryPurple : _textMain,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(color: _primaryPurple, borderRadius: BorderRadius.circular(6)),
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
                      style: const TextStyle(fontSize: 11.5, color: _textMuted),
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
                  color: dev.online ? const Color(0xFFEFF8E6) : const Color(0xFFFFEFEF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: dev.online ? _onlineColor : _offlineColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dev.online ? s.online : s.offline,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: dev.online ? _onlineColor : _offlineColor,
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
