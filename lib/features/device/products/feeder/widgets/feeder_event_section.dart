import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import '../models/feeder_event_dto.dart';

/// 喂食器主控页「设备事件」精简头部（标题 + 刷新/加载圈 + 查看全部入口）
class FeederEventPreviewHeader extends StatelessWidget {
  final bool isLoading;
  final int totalCount;
  final VoidCallback onRefresh;
  final VoidCallback onViewAll;

  const FeederEventPreviewHeader({
    super.key,
    required this.isLoading,
    required this.totalCount,
    required this.onRefresh,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Row(
      children: [
        Text(
          s.deviceEvents,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textMain),
        ),
        if (totalCount > 0) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 1.5),
            decoration: BoxDecoration(color: AppColors.pillGray, borderRadius: BorderRadius.circular(8)),
            child: Text(
              '$totalCount',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
            ),
          ),
        ],
        const SizedBox(width: 8),
        if (isLoading)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.primary),
          )
        else
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRefresh,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.refresh_rounded, size: 17, color: AppColors.textMuted),
            ),
          ),
        const Spacer(),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onViewAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.eventViewAll,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 独立「设备事件」页顶部控制栏（日期切换器 + 全部/已识别筛选胶囊）
class FeederEventHeader extends StatelessWidget {
  final DateTime selectedDate;
  final bool isToday;
  final bool canGoNext;
  final FeederEventFilter filter;
  final int totalCount;
  final int recognizedCount;
  final bool showTitle;
  final ValueChanged<int> onShiftDate;
  final VoidCallback onPickDate;
  final ValueChanged<FeederEventFilter> onFilterChanged;

  const FeederEventHeader({
    super.key,
    required this.selectedDate,
    required this.isToday,
    required this.canGoNext,
    required this.filter,
    required this.totalCount,
    required this.recognizedCount,
    this.showTitle = true,
    required this.onShiftDate,
    required this.onPickDate,
    required this.onFilterChanged,
  });

  String _formatDateLabel(S s) {
    if (isToday) return s.eventToday;
    final m = selectedDate.month.toString().padLeft(2, '0');
    final d = selectedDate.day.toString().padLeft(2, '0');
    final nowYear = DateTime.now().year;
    if (selectedDate.year != nowYear) {
      return '${selectedDate.year}-$m-$d';
    }
    return '$m-$d';
  }

  Widget _buildDateStepper(S s) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStepButton(icon: Icons.chevron_left_rounded, enabled: true, onTap: () => onShiftDate(-1)),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onPickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today_rounded, size: 12.5, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    _formatDateLabel(s),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMain),
                  ),
                ],
              ),
            ),
          ),
          _buildStepButton(icon: Icons.chevron_right_rounded, enabled: canGoNext, onTap: () => onShiftDate(1)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    if (!showTitle) {
      return Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip(
                    label: totalCount > 0 ? '${s.eventFilterAll} ($totalCount)' : s.eventFilterAll,
                    selected: filter == FeederEventFilter.all,
                    onTap: () => onFilterChanged(FeederEventFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    label: recognizedCount > 0
                        ? '${s.eventFilterRecognized} ($recognizedCount)'
                        : s.eventFilterRecognized,
                    selected: filter == FeederEventFilter.recognized,
                    onTap: () => onFilterChanged(FeederEventFilter.recognized),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildDateStepper(s),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.deviceEvents,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textMain),
              ),
            ),
            const SizedBox(width: 8),
            _buildDateStepper(s),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildFilterChip(
              label: totalCount > 0 ? '${s.eventFilterAll} ($totalCount)' : s.eventFilterAll,
              selected: filter == FeederEventFilter.all,
              onTap: () => onFilterChanged(FeederEventFilter.all),
            ),
            const SizedBox(width: 8),
            _buildFilterChip(
              label: recognizedCount > 0 ? '${s.eventFilterRecognized} ($recognizedCount)' : s.eventFilterRecognized,
              selected: filter == FeederEventFilter.recognized,
              onTap: () => onFilterChanged(FeederEventFilter.recognized),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepButton({required IconData icon, required bool enabled, required VoidCallback onTap}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 28,
        height: 30,
        child: Icon(icon, size: 18, color: enabled ? AppColors.textMain : AppColors.textDisabled),
      ),
    );
  }

  Widget _buildFilterChip({required String label, required bool selected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5.5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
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
}

/// 单条设备事件卡片（左侧封面 + 加载圈 + 右下角媒体角标；右侧时间 + 识别标签 + 标题 + 非重复摘要）
class FeederEventCard extends StatelessWidget {
  final FeederEventDto event;
  final bool isOpeningMedia;
  final VoidCallback onTap;

  const FeederEventCard({super.key, required this.event, required this.isOpeningMedia, required this.onTap});

  String _resolveFallbackTitle(S s) {
    final t = event.type.trim().toLowerCase();
    if (t == 'motion') return s.eventTypeMotion;
    if (event.isVideo) return s.eventTypeVideo;
    if (t == 'rolling') return s.eventTypeRolling;
    return s.eventTypeSnapshot;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool recognized = event.isRecognized;
    final String titleText = recognized ? event.title! : _resolveFallbackTitle(s);
    final String briefText = event.displayBrief;
    final primaryPet = event.primaryPet;

    return AppCard(
      borderRadius: 18,
      borderColor: AppColors.divider,
      padding: const EdgeInsets.all(11),
      onTap: isOpeningMedia ? null : onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左侧封面缩略图 + 加载圈 + 媒体角标
          SizedBox(
            width: 106,
            height: 68,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: AppColors.pillGray),
                  if (event.coverUrl.isNotEmpty)
                    Image.network(
                      event.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildThumbFallback(),
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 1.8, color: AppColors.primary),
                          ),
                        );
                      },
                    )
                  else
                    _buildThumbFallback(),

                  // 右下角媒体类型角标（视频时长 / 图片数量）
                  Positioned(right: 5, bottom: 5, child: _buildMediaBadge()),

                  // 签名 URL 续期中遮罩
                  if (isOpeningMedia)
                    Container(
                      color: Colors.black38,
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // 右侧文案与识别状态标签
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      event.formattedTime,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: _buildRecognitionBadge(s, recognized: recognized, pet: primaryPet),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  titleText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: recognized ? 14 : 13.5,
                    fontWeight: recognized ? FontWeight.w700 : FontWeight.w500,
                    color: recognized ? AppColors.textMain : AppColors.textSecondary,
                  ),
                ),
                if (briefText.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    briefText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textDisabled),
        ],
      ),
    );
  }

  Widget _buildThumbFallback() {
    return Center(
      child: Icon(
        event.isVideo ? Icons.videocam_outlined : Icons.image_outlined,
        size: 24,
        color: AppColors.textDisabled,
      ),
    );
  }

  Widget _buildMediaBadge() {
    final bool isVideo = event.isVideo;
    final String badgeText = isVideo
        ? event.formattedDuration
        : (event.previewImageUrls.length > 1 ? '${event.previewImageUrls.length}' : '');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5.5, vertical: 2),
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVideo ? Icons.play_arrow_rounded : Icons.photo_camera_outlined,
            size: isVideo ? 12.5 : 11,
            color: Colors.white,
          ),
          if (badgeText.isNotEmpty) ...[
            const SizedBox(width: 2.5),
            Text(
              badgeText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecognitionBadge(S s, {required bool recognized, FeederEventPetDto? pet}) {
    if (!recognized) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(color: AppColors.pillGray, borderRadius: BorderRadius.circular(8)),
        child: Text(
          s.eventUnrecognizedBadge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.textMuted),
        ),
      );
    }

    final bool hasPetName = pet != null && pet.name.isNotEmpty;
    final bool hasPetAvatar = pet != null && pet.hasValidAvatar;
    final String label = hasPetName ? pet.name : s.eventRecognizedBadge;

    return Container(
      padding: EdgeInsets.fromLTRB(hasPetAvatar ? 3 : 7, 2, 7, 2),
      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasPetAvatar) ...[
            ClipOval(
              child: Image.network(
                pet.avatarUrl,
                width: 14,
                height: 14,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.pets_rounded, size: 11, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 4),
          ] else ...[
            const Icon(Icons.auto_awesome_rounded, size: 11, color: AppColors.primary),
            const SizedBox(width: 3),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// 清晰的加载中卡片（带主题色加载圈与文案，用于首屏加载及切换日期加载）
class FeederEventLoadingCard extends StatelessWidget {
  const FeederEventLoadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return AppCard(
      borderRadius: 18,
      borderColor: AppColors.divider,
      showShadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            s.eventLoading,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// 空态 / 错误态卡片
class FeederEventEmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const FeederEventEmptyCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderRadius: 18,
      borderColor: AppColors.divider,
      showShadow: false,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: AppColors.textDisabled),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted, height: 1.4),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 底部加载更多 / 全部已展示尾条
class FeederEventFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMore;
  final bool hasItems;
  final VoidCallback onLoadMore;

  const FeederEventFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.hasItems,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 28),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
              const SizedBox(width: 8),
              Text(s.eventLoading, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }

    if (hasMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 10, 0, 28),
        child: Center(
          child: TextButton(
            onPressed: onLoadMore,
            child: Text(
              s.loadMore,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
          ),
        ),
      );
    }

    if (hasItems) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 28),
        child: Center(
          child: Text(s.eventAllShown, style: const TextStyle(fontSize: 11, color: AppColors.textDisabled)),
        ),
      );
    }

    return const SizedBox(height: 28);
  }
}
