import 'package:flutter/material.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import '../models/pet_dto.dart';
import 'pet_image_preview.dart';

/// 宠物照片墙卡片（默认 5 张 / 关联喂食器时动态切换 2 张 + 超量提醒 + 全屏大图预览）
class PetPhotoSection extends StatelessWidget {
  static const int kDefaultMaxPhotos = 5;
  static const int kAiRecommendedMaxPhotos = 2;
  static const Color _primary = AppTheme.primaryPurple;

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

  String _resolveAddSlotLabel(int count) {
    if (count == 0) return '左侧身照';
    if (count == 1) return '右侧身照';
    return '补充照片';
  }

  @override
  Widget build(BuildContext context) {
    final int maxCount = _maxPhotos;
    final bool canAddMore = photos.length < maxCount;
    final List<String> angleHints = isAiDevice ? const ['左侧身全身', '右侧身全身'] : const ['左侧身全身', '右侧身全身', '正面全身'];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题栏：宠物照片 + 客观计数 + 拍摄建议入口
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
            child: Row(
              children: [
                Text(
                  '宠物照片',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: _isOverAiLimit ? const Color(0xFFFFF4E5) : const Color(0xFFF3F3F8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${photos.length}/$maxCount',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _isOverAiLimit ? const Color(0xFFD97706) : const Color(0xFF777785),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onShowGuide,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.help_outline_rounded, size: 14.5, color: _primary),
                        SizedBox(width: 3),
                        Text(
                          '拍摄建议',
                          style: TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 动态引导条：超量标橙提醒 / 喂食器推荐 2 张 / 默认中性提示
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: _isOverAiLimit ? const Color(0xFFFFF7ED) : const Color(0xFFF7F6FC),
                borderRadius: BorderRadius.circular(12),
                border: _isOverAiLimit ? Border.all(color: const Color(0xFFFED7AA)) : null,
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
                          child: Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFFD97706)),
                        ),
                      ],
                      Expanded(
                        child: Text(
                          _isOverAiLimit
                              ? '已关联喂食器，当前照片超过 $kAiRecommendedMaxPhotos 张可能影响识别速度，建议点击右上角 × 精简至 $kAiRecommendedMaxPhotos 张清晰侧身全身照'
                              : (isAiDevice
                                    ? '已关联喂食器，建议上传 $kAiRecommendedMaxPhotos 张左右侧身清晰全身照（单宠入镜，避免模糊与遮挡）：'
                                    : '建议上传清晰侧身或全身照，完整记录爱宠毛色与体型（最多 $kDefaultMaxPhotos 张）：'),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _isOverAiLimit ? const Color(0xFFB45309) : const Color(0xFF666673),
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFE7E5F5)),
                          ),
                          child: Text(
                            tag,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF5D577A),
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
                        onTap: () => PetImagePreview.showPhotos(
                          context,
                          photos: photos,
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
                              color: const Color(0xFFF0EFF5),
                              child: const Icon(Icons.pets, color: Colors.grey),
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
                        color: const Color(0xFFF9F9FC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (photos.length >= 2 && !isAiDevice)
                              ? const Color(0xFFE2E2EA)
                              : _primary.withValues(alpha: 0.35),
                          width: 1.3,
                        ),
                      ),
                      child: isUploading
                          ? const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(color: _primary, strokeWidth: 2),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: (photos.length >= 2 && !isAiDevice) ? const Color(0xFF8C8C96) : _primary,
                                  size: 25,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _resolveAddSlotLabel(photos.length),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: (photos.length >= 2 && !isAiDevice) ? const Color(0xFF8C8C96) : _primary,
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
              child: Text(
                '已传满 $maxCount 张，点击照片可放大预览或删除',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF8C8C96)),
              ),
            ),
        ],
      ),
    );
  }
}
