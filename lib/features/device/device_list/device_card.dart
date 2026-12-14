import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_device_image.dart';
import 'package:fullxpet/common/widgets/skeleton_box.dart';
import 'package:fullxpet/features/device/device_provider.dart';

class DeviceCard extends StatelessWidget {
  final String deviceName;
  final String productName; // 如 "智能猫砂盆 3.0"
  final bool isOnline;
  final String imageUrl;
  final CardBadgeList badges; // 动态设备数据微摘要
  final bool isGridMode;
  final VoidCallback? onTap;

  const DeviceCard({
    super.key,
    required this.deviceName,
    this.productName = '',
    required this.isOnline,
    required this.imageUrl,
    this.badges = const [],
    this.isGridMode = false,
    this.onTap,
  });

  static const int kMaxNicknameLength = 16;

  String get _formattedName {
    final clean = deviceName.trim();
    if (clean.isEmpty) return 'FULLXPET';
    if (clean.characters.length <= kMaxNicknameLength) return clean;
    return '${clean.characters.take(kMaxNicknameLength)}…';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return isGridMode ? _buildGridCard(s) : _buildListCard(s);
  }

  /// 1. 单列卡片：左图 + 中间主副标题 + 右侧状态胶囊 + 底部动态数据
  Widget _buildListCard(S s) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      borderColor: AppColors.pillGray,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 上半层：左图（视觉锚点） + 中间名称与型号 + 右侧状态胶囊
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildDeviceThumb(size: 60),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formattedName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textMain),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (productName.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        productName,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _buildStatusBadge(s),
            ],
          ),

          // 下半层：在线设备固定预留数据微摘要区，防止异步 DP 返回时卡片高度跳动
          if (isOnline) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: badges.isNotEmpty
                        ? Wrap(spacing: 8, runSpacing: 6, children: badges.map((b) => _buildDataBadge(b)).toList())
                        : const Wrap(
                            spacing: 8,
                            children: [
                              SkeletonBox(width: 72, height: 22, borderRadius: 8),
                              SkeletonBox(width: 64, height: 22, borderRadius: 8),
                            ],
                          ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textDisabled),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 2. 双列宫格卡片
  Widget _buildGridCard(S s) {
    final DeviceCardBadge? primaryBadge = badges.isNotEmpty ? badges.first : null;

    return AppCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.pillGray,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDeviceThumb(size: 48),
              const SizedBox(width: 6),
              Flexible(child: _buildStatusBadge(s, isCompact: true)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formattedName,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textMain),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (productName.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  productName,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
          if (primaryBadge != null)
            _buildDataBadge(primaryBadge)
          else if (isOnline)
            const SkeletonBox(width: 72, height: 20, borderRadius: 8)
          else
            const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// 右侧在线/离线状态胶囊
  Widget _buildStatusBadge(S s, {bool isCompact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 8 : 10, vertical: isCompact ? 3 : 4),
      decoration: BoxDecoration(
        color: isOnline ? AppColors.onlineBg : AppColors.dangerBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: isOnline ? AppColors.online : AppColors.offline, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              isOnline ? s.online : s.offline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isCompact ? 10 : 11,
                fontWeight: FontWeight.bold,
                color: isOnline ? AppColors.online : AppColors.offline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 底部数据微摘要胶囊
  Widget _buildDataBadge(DeviceCardBadge badge) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: badge.isHighlight ? AppColors.primaryLight : AppColors.pageBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badge.icon, size: 11, color: badge.isHighlight ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              badge.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: badge.isHighlight ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceThumb({required double size}) {
    return AppDeviceImage(
      imageUrl: imageUrl,
      width: size,
      height: size,
      borderRadius: 16,
      padding: const EdgeInsets.all(5),
      backgroundColor: AppColors.pageBg,
      placeholderIcon: Icons.devices_other_rounded,
      placeholderColor: AppColors.primary,
      placeholderIconSize: size * 0.45,
    );
  }
}
