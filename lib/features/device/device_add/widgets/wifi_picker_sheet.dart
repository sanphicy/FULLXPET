import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import '../models/ble_packet_codec.dart';

class WifiPickerSheet {
  static Future<String?> show(BuildContext context, {required List<WifiMap> wifiList, required String currentSsid}) {
    final validList = wifiList.where((w) => (w['ssid']?.toString().trim() ?? '').isNotEmpty).toList();

    return AppBottomSheet.show<String>(
      context,
      maxHeightFactor: 0.62,
      builder: (_) => _WifiPickerSheetBody(wifiList: validList, currentSsid: currentSsid.trim()),
    );
  }
}

class _WifiPickerSheetBody extends StatelessWidget {
  final List<WifiMap> wifiList;
  final String currentSsid;

  const _WifiPickerSheetBody({required this.wifiList, required this.currentSsid});

  IconData _resolveSignalIcon(int rssi) {
    if (rssi >= -60) return Icons.wifi_rounded;
    if (rssi >= -75) return Icons.wifi_2_bar_rounded;
    return Icons.wifi_1_bar_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  s.selectNearbyWifi,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            itemCount: wifiList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = wifiList[index];
              final String ssid = item['ssid']?.toString() ?? '';
              final int rssi = (item['rssi'] as num?)?.toInt() ?? -70;
              final bool isSelected = ssid == currentSsid;

              return Material(
                color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surfaceGray,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context, ssid),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    child: Row(
                      children: [
                        Icon(
                          _resolveSignalIcon(rssi),
                          size: 19,
                          color: isSelected ? AppColors.primary : AppColors.textMuted,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            ssid,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isSelected) const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
