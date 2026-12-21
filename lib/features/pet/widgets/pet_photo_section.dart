import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';
import '../models/pet_dto.dart';

/// 宠物照片墙卡片：
/// - 第 1 槽固定为「正面·头像」同步展示位（与顶部头像共享 avatar 字段，绝不写入 photos 数组）
/// - 其余槽位为 photos 列表（关联喂食器上限 3 张，含头像共 4 张；默认上限 5 张，含头像共 6 张）
class PetPhotoSection extends StatelessWidget {
  static const int kDefaultMaxPhotos = 5;
  static const int kAiRecommendedMaxPhotos = 3;

  final String avatarDisplay;
  final bool isUploadingAvatar;
  final List<PetPhotoDto> photos;
  final bool isUploading;
  final bool isAiDevice;
  final VoidCallback onPickAvatar;
  final VoidCallback onAddPhoto;
  final ValueChanged<int> onRemovePhoto;
  final VoidCallback onShowGuide;

  const PetPhotoSection({
    super.key,
    required this.avatarDisplay,
    required this.isUploadingAvatar,
    required this.photos,
    required this.isUploading,
    required this.isAiDevice,
    required this.onPickAvatar,
    required this.onAddPhoto,
    required this.onRemovePhoto,
    required this.onShowGuide,
  });

  int get _maxPhotos => isAiDevice ? kAiRecommendedMaxPhotos : kDefaultMaxPhotos;

  bool get _hasAvatar => avatarDisplay.trim().isNotEmpty;

  /// UI 展示总数（1 张正面头像 + photos 数量）
  int get _displayTotalCount => photos.length + (_hasAvatar ? 1 : 0);

  /// UI 展示总上限（关联喂食器 1+3=4 张，默认 1+5=6 张）
  int get _displayMaxTotal => _maxPhotos + 1;

  bool get _isOverAiLimit => isAiDevice && photos.length > kAiRecommendedMaxPhotos;

  String _resolveAddSlotLabel(S s, int count) {
    if (count == 0) return s.leftSidePhoto;
    if (count == 1) return s.rightSidePhoto;
    if (count == 2) return s.backPhoto;
    return s.addMorePhoto;
  }

  void _handleAvatarSlotTap(BuildContext context, S s) {
    if (isUploadingAvatar) return;
    if (_hasAvatar) {
      AppImagePreview.showSingle(
        context,
        imageUrl: avatarDisplay,
        title: s.petAvatar,
        actionLabel: s.replaceAvatar,
        actionIcon: Icons.photo_camera_outlined,
        onAction: onPickAvatar,
      );
    } else {
      onPickAvatar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool canAddMorePhotos = photos.length < _maxPhotos;
    final bool isAllFull = _hasAvatar && !canAddMorePhotos && !_isOverAiLimit;
    final List<String> angleHints = [s.frontAvatarTag, s.leftSideFull, s.rightSideFull, s.backFull];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏：宠物照片 + 含头像总计数（4 张 / 6 张）+ 拍摄建议入口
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
                    '$_displayTotalCount/$_displayMaxTotal',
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

          // 动态引导条：超量标橙提醒 / 喂食器推荐含头像共 4 张 / 默认中性提示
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
                              : (isAiDevice ? s.aiPhotoHint(_displayMaxTotal) : s.defaultPhotoHint(_displayMaxTotal)),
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

          // 照片网格：第 1 位固定为同步头像槽 + 后续为 photos 照片与加图框
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildSyncedAvatarSlot(context, s),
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
                if (canAddMorePhotos)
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
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    _resolveAddSlotLabel(s, photos.length),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: (photos.length >= kAiRecommendedMaxPhotos && !isAiDevice)
                                          ? AppColors.textMuted
                                          : AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
              ],
            ),
          ),

          if (isAllFull)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                s.photoFull(_displayMaxTotal),
                style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
              ),
            ),
        ],
      ),
    );
  }

  /// 第 1 位同步头像槽（仅 UI 展示同步，不写入 photos 数组）
  Widget _buildSyncedAvatarSlot(BuildContext context, S s) {
    if (!_hasAvatar) {
      return GestureDetector(
        onTap: isUploadingAvatar ? null : onPickAvatar,
        child: Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.45), width: 1.3),
          ),
          child: isUploadingAvatar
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
                    const Icon(Icons.add_a_photo_outlined, color: AppColors.primary, size: 23),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        s.frontAvatarSlot,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () => _handleAvatarSlotTap(context, s),
          child: Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.45), width: 1.3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10.8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    avatarDisplay,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.pillGray,
                      child: const Icon(Icons.pets, color: AppColors.textHint),
                    ),
                  ),
                  if (isUploadingAvatar)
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
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                      color: AppColors.primary.withValues(alpha: 0.86),
                      child: Text(
                        s.frontAvatarBadge,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: isUploadingAvatar ? null : onPickAvatar,
            child: Container(
              padding: const EdgeInsets.all(3.5),
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 12),
            ),
          ),
        ),
      ],
    );
  }
}
