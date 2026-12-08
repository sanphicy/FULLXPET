import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import '../models/ble_packet_codec.dart';

class WifiPickerSheet {
  static Future<String?> show(BuildContext context, {required List<WifiMap> wifiList, required String currentSsid}) {
    final validList = wifiList.where((w) => (w['ssid']?.toString().trim() ?? '').isNotEmpty).toList();

    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WifiPickerSheetBody(wifiList: validList, currentSsid: currentSsid.trim()),
    );
  }
}

class _WifiPickerSheetBody extends StatelessWidget {
  final List<WifiMap> wifiList;
  final String currentSsid;

  const _WifiPickerSheetBody({required this.wifiList, required this.currentSsid});

  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _textMain = Color(0xFF222222);
  static const Color _textSub = Color(0xFF8C8C96);

  IconData _resolveSignalIcon(int rssi) {
    if (rssi >= -60) return Icons.wifi_rounded;
    if (rssi >= -75) return Icons.wifi_2_bar_rounded;
    return Icons.wifi_1_bar_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Container(
      constraints: BoxConstraints(maxHeight: 0.62.sh),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10.h),
            Container(
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(color: const Color(0xFFE2E2EA), borderRadius: BorderRadius.circular(2.r)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 12.w, 10.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.selectNearbyWifi,
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: _textMain),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF9999A6)),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.w),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF0F0F5)),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
                itemCount: wifiList.length,
                separatorBuilder: (_, __) => SizedBox(height: 8.h),
                itemBuilder: (context, index) {
                  final item = wifiList[index];
                  final String ssid = item['ssid']?.toString() ?? '';
                  final int rssi = (item['rssi'] as num?)?.toInt() ?? -70;
                  final bool isSelected = ssid == currentSsid;

                  return Material(
                    color: isSelected ? _primaryPurple.withValues(alpha: 0.08) : const Color(0xFFF7F7FA),
                    borderRadius: BorderRadius.circular(14.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: () => Navigator.pop(context, ssid),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
                        child: Row(
                          children: [
                            Icon(_resolveSignalIcon(rssi), size: 19.w, color: isSelected ? _primaryPurple : _textSub),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                ssid,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                  color: isSelected ? _primaryPurple : _textMain,
                                ),
                              ),
                            ),
                            if (isSelected) Icon(Icons.check_rounded, size: 18.w, color: _primaryPurple),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
