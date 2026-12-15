import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/features/device/device_provider.dart';
import 'package:fullxpet/features/device/models/device_item_dto.dart';
import 'package:fullxpet/features/device/repositories/device_repository.dart';
import 'package:fullxpet/locator.dart';
import '../models/pet_dto.dart';

/// 宠物编辑页已绑定设备统一卡片（展示已选设备明细、状态徽章、一键复制 ID 与修改绑定入口）
class PetBoundDevicesCard extends StatelessWidget {
  final Set<String> selectedDeviceIds;
  final Set<String> initialDeviceIds;
  final bool isEditMode;
  final List<LinkedDeviceDto> initialLinkedDevices;
  final DeviceProvider deviceProvider;
  final VoidCallback onEditBindingTap;

  const PetBoundDevicesCard({
    super.key,
    required this.selectedDeviceIds,
    required this.initialDeviceIds,
    required this.isEditMode,
    required this.initialLinkedDevices,
    required this.deviceProvider,
    required this.onEditBindingTap,
  });

  String _formatDateFromTimestamp(int timestamp) {
    final ms = timestamp < 100000000000 ? timestamp * 1000 : timestamp;
    final dt = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _resolveDeviceImageUrl({DeviceItemDto? deviceItem, String productId = ''}) {
    if (deviceItem != null) {
      return deviceProvider.resolveImageUrl(deviceItem);
    }
    if (productId.isNotEmpty) {
      return locator<DeviceRepository>().getProduct(productId)?.thumbnailUrl ?? '';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final allDevices = deviceProvider.devices;
    final linkedMap = <String, LinkedDeviceDto>{
      for (final d in initialLinkedDevices)
        if (d.deviceId.isNotEmpty) d.deviceId: d,
    };
    final deviceMap = <String, DeviceItemDto>{
      for (final d in allDevices)
        if (d.deviceId.isNotEmpty) d.deviceId: d,
    };

    final selectedList = selectedDeviceIds.toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          s.boundDevices,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (selectedList.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(
                          s.deviceUnit(selectedList.length),
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onEditBindingTap,
                  icon: Icon(
                    selectedList.isEmpty ? Icons.add_link_rounded : Icons.tune_rounded,
                    size: 15,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    selectedList.isEmpty ? s.selectDevice : s.modifyBinding,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          if (selectedList.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: GestureDetector(
                onTap: onEditBindingTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const Icon(Icons.link_off_rounded, size: 18, color: AppColors.textDisabled),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(s.noBoundDevice, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textDisabled),
                    ],
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: List.generate(selectedList.length, (index) {
                  final id = selectedList[index];
                  final linked = linkedMap[id];
                  final deviceItem = deviceMap[id];

                  final productId = (deviceItem?.productId.isNotEmpty == true)
                      ? deviceItem!.productId
                      : (linked?.productId ?? '');
                  final displayName = (deviceItem?.nickname.isNotEmpty == true)
                      ? deviceItem!.nickname
                      : ((linked?.nickname.isNotEmpty == true) ? linked!.nickname : id);
                  final displayId = deviceItem != null ? deviceProvider.resolveDisplayId(deviceItem) : id;
                  final linkedDateStr = (linked != null && linked.linkedAt > 0)
                      ? _formatDateFromTimestamp(linked.linkedAt)
                      : '';
                  final isNewlyAdded = isEditMode && !initialDeviceIds.contains(id);

                  return Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.surfaceGray, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AppDeviceImage(
                            imageUrl: _resolveDeviceImageUrl(deviceItem: deviceItem, productId: productId),
                            width: 40,
                            height: 40,
                            borderRadius: 12,
                            padding: const EdgeInsets.all(4),
                            backgroundColor: AppColors.cardBg,
                            placeholderIcon: Icons.devices_rounded,
                            placeholderColor: AppColors.primary,
                            placeholderIconSize: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      displayName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMain,
                                      ),
                                    ),
                                    if (isNewlyAdded)
                                      _buildDeviceTag(
                                        label: s.pendingSave,
                                        bgColor: AppColors.warningBg,
                                        textColor: AppColors.warningAmber,
                                      ),
                                    if (linked?.isPrimary == true)
                                      _buildDeviceTag(
                                        label: s.primaryDevice,
                                        bgColor: AppColors.primary.withValues(alpha: 0.12),
                                        textColor: AppColors.primary,
                                      ),
                                    if (linked?.isDefaultOnDevice == true)
                                      _buildDeviceTag(
                                        label: s.defaultPet,
                                        bgColor: AppColors.successBgSoft,
                                        textColor: AppColors.successDark,
                                      ),
                                  ],
                                ),
                                if (linkedDateStr.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    s.boundOn(linkedDateStr),
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                  ),
                                ],
                                if (displayId.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () async {
                                      await Clipboard.setData(ClipboardData(text: displayId));
                                      if (context.mounted) {
                                        context.showAppToast(message: s.deviceIdCopied, type: AppToastType.success);
                                      }
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'ID: $displayId',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.copy_rounded, size: 12, color: AppColors.textHint),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceTag({required String label, required Color bgColor, required Color textColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: textColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
