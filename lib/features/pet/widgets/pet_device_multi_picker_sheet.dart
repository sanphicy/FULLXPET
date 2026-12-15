import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';

/// 宠物绑定智能设备多选底部弹窗（确认时返回选中的设备 ID 集合，取消返回 null）
class PetDeviceMultiPickerSheet {
  static Future<Set<String>?> show(
    BuildContext context, {
    required List<DeviceItemDto> devices,
    required Set<String> initialSelectedIds,
    required DeviceProvider deviceProvider,
  }) {
    return AppBottomSheet.show<Set<String>>(
      context,
      maxHeightFactor: 0.7,
      builder: (_) => _PetDeviceMultiPickerBody(
        devices: devices,
        initialSelectedIds: initialSelectedIds,
        deviceProvider: deviceProvider,
      ),
    );
  }
}

class _PetDeviceMultiPickerBody extends StatefulWidget {
  final List<DeviceItemDto> devices;
  final Set<String> initialSelectedIds;
  final DeviceProvider deviceProvider;

  const _PetDeviceMultiPickerBody({
    required this.devices,
    required this.initialSelectedIds,
    required this.deviceProvider,
  });

  @override
  State<_PetDeviceMultiPickerBody> createState() => _PetDeviceMultiPickerBodyState();
}

class _PetDeviceMultiPickerBodyState extends State<_PetDeviceMultiPickerBody> {
  late final Set<String> _tempSelected;

  @override
  void initState() {
    super.initState();
    _tempSelected = Set<String>.from(widget.initialSelectedIds);
  }

  void _toggleDevice(String deviceId) {
    setState(() {
      if (_tempSelected.contains(deviceId)) {
        _tempSelected.remove(deviceId);
      } else {
        _tempSelected.add(deviceId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.selectBoundDevices,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(s.multiDeviceSubtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textHint),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Flexible(
          child: widget.devices.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Center(
                    child: Text(s.noBindableDevice, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: widget.devices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final d = widget.devices[index];
                    final isSelected = _tempSelected.contains(d.deviceId);
                    final displayId = widget.deviceProvider.resolveDisplayId(d);

                    return _buildDevicePickerOption(
                      title: d.nickname.isNotEmpty ? d.nickname : displayId,
                      subtitle: 'ID: $displayId',
                      imageUrl: widget.deviceProvider.resolveImageUrl(d),
                      isSelected: isSelected,
                      onTap: () => _toggleDevice(d.deviceId),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () => Navigator.pop(context, Set<String>.from(_tempSelected)),
              child: Text(
                _tempSelected.isEmpty ? s.confirmNoBind : s.confirmSelectedDevices(_tempSelected.length),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDevicePickerOption({
    required String title,
    required String subtitle,
    required String imageUrl,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surfaceGray,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              AppDeviceImage(
                imageUrl: imageUrl,
                width: 38,
                height: 38,
                borderRadius: 11,
                padding: const EdgeInsets.all(4),
                backgroundColor: AppColors.cardBg,
                placeholderIcon: Icons.devices_rounded,
                placeholderColor: isSelected ? AppColors.primary : AppColors.textMuted,
                placeholderIconSize: 19,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? AppColors.primary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: isSelected ? AppColors.primary : AppColors.textDisabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
