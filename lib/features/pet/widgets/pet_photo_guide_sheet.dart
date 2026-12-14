import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';

/// 宠物头像（正面含头与前肢）/ 照片墙（侧身全身）拍摄引导与选图弹窗
class PetPhotoGuideSheet extends StatelessWidget {
  final bool isAvatar;
  final String petType; // 'cat' | 'dog'
  final bool isAiDevice;
  final bool showActionButtons;

  const PetPhotoGuideSheet({
    super.key,
    required this.isAvatar,
    required this.petType,
    this.isAiDevice = false,
    this.showActionButtons = true,
  });

  /// 弹出带拍摄指引的「拍照 / 相册」选择面板
  static Future<ImageSource?> show(
    BuildContext context, {
    required bool isAvatar,
    required String petType,
    bool isAiDevice = false,
  }) {
    return AppBottomSheet.show<ImageSource>(
      context,
      builder: (_) =>
          PetPhotoGuideSheet(isAvatar: isAvatar, petType: petType, isAiDevice: isAiDevice, showActionButtons: true),
    );
  }

  /// 仅查看拍摄建议（点击卡片右上角入口时调用）
  static Future<void> showTipsOnly(
    BuildContext context, {
    required bool isAvatar,
    required String petType,
    bool isAiDevice = false,
  }) {
    return AppBottomSheet.show<void>(
      context,
      builder: (_) =>
          PetPhotoGuideSheet(isAvatar: isAvatar, petType: petType, isAiDevice: isAiDevice, showActionButtons: false),
    );
  }

  String _resolveGuideAsset({required bool isAvatar, required bool isDog}) {
    if (isDog) {
      return isAvatar ? 'assets/images/pet/pet_guide_dog_front.webp' : 'assets/images/pet/pet_guide_dog_side.webp';
    }
    return isAvatar ? 'assets/images/pet/pet_guide_cat_front.webp' : 'assets/images/pet/pet_guide_cat_side.webp';
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final bool isDog = petType == 'dog';
    final String petLabel = isDog ? s.dog : s.cat;

    final String title = isAvatar ? s.uploadFrontAvatar(petLabel) : s.uploadSidePhoto(petLabel);
    final String subtitle = isAvatar
        ? (isAiDevice ? s.aiAvatarSubtitle : s.avatarSubtitle)
        : (isAiDevice ? s.aiPhotoSubtitle : s.photoSubtitle);

    final List<String> goodTips = isAvatar
        ? [s.guideTipFront, s.guideTipLight]
        : [s.guideTipDistance, s.guideTipSidePose];

    final List<String> badTips = isAvatar
        ? [s.guideTipBadBacklight, s.guideTipBadMulti]
        : [s.guideTipBadCloseup, s.guideTipBadMultiBlur];

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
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
          const SizedBox(height: 14),

          // 构图示意卡片
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(14)),
                  clipBehavior: Clip.antiAlias,
                  padding: const EdgeInsets.all(4),
                  child: Image.asset(
                    _resolveGuideAsset(isAvatar: isAvatar, isDog: isDog),
                    fit: BoxFit.contain,
                    cacheWidth: 320,
                    errorBuilder: (_, __, ___) =>
                        const Center(child: Icon(Icons.pets_rounded, size: 36, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTipGroup(
                        badge: s.suggestComposition,
                        badgeBg: AppColors.successBgSoft,
                        badgeColor: AppColors.successDark,
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.successDark,
                        tips: goodTips,
                      ),
                      const SizedBox(height: 10),
                      _buildTipGroup(
                        badge: s.avoidTips,
                        badgeBg: AppColors.dangerBg,
                        badgeColor: AppColors.danger,
                        icon: Icons.cancel_rounded,
                        iconColor: AppColors.danger,
                        tips: badTips,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (showActionButtons) ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textMain,
                        backgroundColor: AppColors.surfaceGray,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => Navigator.pop(context, ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(
                        s.chooseFromGallery,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => Navigator.pop(context, ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined, size: 18),
                      label: Text(s.takePhoto, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            SizedBox(
              height: 44,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(s.iUnderstand, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTipGroup({
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
    required IconData icon,
    required Color iconColor,
    required List<String> tips,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(6)),
          child: Text(
            badge,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: badgeColor),
          ),
        ),
        const SizedBox(height: 5),
        for (final tip in tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 12.5, color: iconColor),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
