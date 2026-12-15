import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_avatar.dart';
import 'package:fullxpet/common/widgets/app_image_preview.dart';

/// 宠物编辑页头像区组件（支持已有头像全屏预览、相机角标更换、上传态遮罩与正面照提示胶囊）
class PetAvatarSection extends StatelessWidget {
  final String avatarDisplay;
  final bool isUploading;
  final bool isAiDevice;
  final VoidCallback onPickAvatar;

  const PetAvatarSection({
    super.key,
    required this.avatarDisplay,
    required this.isUploading,
    required this.isAiDevice,
    required this.onPickAvatar,
  });

  void _handleAvatarTap(BuildContext context, S s) {
    if (avatarDisplay.isNotEmpty) {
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

    return Center(
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: () => _handleAvatarTap(context, s),
                child: AppAvatar(avatarUrl: avatarDisplay, radius: 46),
              ),
              if (isUploading)
                Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                  child: const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    ),
                  ),
                ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: onPickAvatar,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onPickAvatar,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.center_focus_weak_rounded, size: 13.5, color: AppColors.primary),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      isAiDevice ? s.aiAvatarHint : s.avatarHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
