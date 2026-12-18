import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import '../models/pet_dto.dart';

/// 宠物照片墙卡片（默认 5 张 / 关联喂食器时动态切换 3 张 + 超量提醒 + 全屏大图预览）
class PetPhotoSection extends StatelessWidget {
  static const int kDefaultMaxPhotos = 5;
  static const int kAiRecommendedMaxPhotos = 3;

  final List<PetPhotoDto> photos;
  final bool isUploading;
  final bool isAiDevice;
  final VoidCallback onAddPhoto;
  final ValueChanged<int> onRemovePhoto;
  final VoidCallback onShowGuide;

  const PetPhotoSection({
    super.key,
    required this.photos,
    required this.isUploading,
    required this.isAiDevice,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.onShowGuide,
  });

  int get _maxPhotos => isAiDevice ? kAiRecommendedMaxPhotos : kDefaultMaxPhotos;

  bool get _isOverAiLimit => isAiDevice && photos.length > kAiRecommendedMaxPhotos;

  String _resolveAddSlotLabel(S s, int count) {
    if (count == 0) return s.leftSidePhoto;
    if (count == 1) return s.rightSidePhoto;
    if (count == 2) return s.backPhoto;
    return s.addMorePhoto;
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final int maxCount = _maxPhotos;
    final bool canAddMore = photos.length < maxCount;
    final List<String> angleHints = isAiDevice
        ? [s.leftSideFull, s.rightSideFull, s.backFull]
        : [s.leftSideFull, s.rightSideFull, s.backFull, s.frontFull];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏：宠物照片 + 客观计数 + 拍摄建议入口
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
            child: Row(
              children: [
                Text(
                  s.petPhotos,
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: _isOverAiLimit ? AppColors.warningBg : AppColors.pillGray,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${photos.length}/$maxCount',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _isOverAiLimit ? AppColors.warningAmber : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onShowGuide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.help_outline_rounded, size: 14.5, color: AppColors.primary),
                        const SizedBox(width: 3),
                        Text(
                          s.shootingGuide,
                          style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 动态引导条：超量标橙提醒 / 喂食器推荐 3 张 / 默认中性提示
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: _isOverAiLimit ? AppColors.warningBgSoft : AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
                border: _isOverAiLimit ? Border.all(color: AppColors.warningBorder) : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isOverAiLimit) ...[
                        const Padding(
                          padding: EdgeInsets.only(top: 1.5, right: 5),
                          child: Icon(Icons.info_outline_rounded, size: 14, color: AppColors.warningAmber),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          _isOverAiLimit
                              ? s.aiOverLimitHint(kAiRecommendedMaxPhotos)
                              : (isAiDevice
                                    ? s.aiPhotoHint(kAiRecommendedMaxPhotos)
                                    : s.defaultPhotoHint(kDefaultMaxPhotos)),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _isOverAiLimit ? AppColors.warningText : AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!_isOverAiLimit) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 5,
                      children: angleHints.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 照片网格（点击缩略图进入全屏大图预览）
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ...photos.asMap().entries.map((entry) {
                  final index = entry.key;
                  final url = entry.value.url;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      GestureDetector(
                        onTap: () => AppImagePreview.showGallery(
                          context,
                          urls: photos.map((e) => e.url).toList(),
                          initialIndex: index,
                          onDelete: onRemovePhoto,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            url,
                            width: 78,
                            height: 78,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 78,
                              height: 78,
                              color: AppColors.pillGray,
                              child: const Icon(Icons.pets, color: AppColors.textHint),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: -6,
                        right: -6,
                        child: GestureDetector(
                          onTap: () => onRemovePhoto(index),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                            child: const Icon(Icons.close, color: Colors.white, size: 13),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
                if (canAddMore)
                  GestureDetector(
                    onTap: isUploading ? null : onAddPhoto,
                    child: Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(
                        color: AppColors.pageBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (photos.length >= kAiRecommendedMaxPhotos && !isAiDevice)
                              ? AppColors.border
                              : AppColors.primary.withValues(alpha: 0.35),
                          width: 1.3,
                        ),
                      ),
                      child: isUploading
                          ? const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: (photos.length >= kAiRecommendedMaxPhotos && !isAiDevice)
                                      ? AppColors.textMuted
                                      : AppColors.primary,
                                  size: 25,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _resolveAddSlotLabel(s, photos.length),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: (photos.length >= kAiRecommendedMaxPhotos && !isAiDevice)
                                        ? AppColors.textMuted
                                        : AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
              ],
            ),
          ),

          if (!canAddMore && !_isOverAiLimit)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(s.photoFull(maxCount), style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
            ),
        ],
      ),
    );
  }
}
