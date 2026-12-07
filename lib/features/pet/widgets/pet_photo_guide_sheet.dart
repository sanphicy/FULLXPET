import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';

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

  static const Color _primary = AppTheme.primaryPurple;

  /// 弹出带拍摄指引的「拍照 / 相册」选择面板
  static Future<ImageSource?> show(
    BuildContext context, {
    required bool isAvatar,
    required String petType,
    bool isAiDevice = false,
  }) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
    final String petLabel = isDog ? '狗狗' : '猫咪';

    final String title = isAvatar ? '上传$petLabel正面头像' : '上传$petLabel侧身 / 全身照';
    final String subtitle = isAvatar
        ? (isAiDevice ? '清晰的正面照（含头和前肢）有助于喂食器更准确地识别爱宠' : '建议使用清晰的正面照（含头和前肢），方便展示与区分爱宠档案')
        : (isAiDevice ? '建议上传左、右侧身全身照（最多 2 张），完整清晰识别更快' : '建议补充左、右侧身等清晰全身照，完整记录毛色花纹与体型');

    final List<String> goodTips = isAvatar
        ? const ['正面平视，完整拍出头部与前肢', '光线充足自然，单只宠物入镜']
        : const ['适当拉开距离，完整拍出侧身与全身', '推荐左、右侧身清晰站姿，主体居中'];

    final List<String> badTips = isAvatar
        ? const ['逆光过暗、画面模糊或背影遮挡', '多只宠物同框，主体不够突出']
        : const ['仅拍局部特写或身体被遮挡', '多只宠物同框、画面模糊或反光'];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFE2E2EA), borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: Color(0xFF222222)),
                        ),
                        const SizedBox(height: 3),
                        Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF8C8C96))),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20, color: Color(0xFF9999A6)),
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
                  color: const Color(0xFFF7F6FC),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _primary.withValues(alpha: 0.14)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      clipBehavior: Clip.antiAlias,
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        _resolveGuideAsset(isAvatar: isAvatar, isDog: isDog),
                        fit: BoxFit.contain,
                        cacheWidth: 320,
                        errorBuilder: (_, __, ___) =>
                            const Center(child: Icon(Icons.pets_rounded, size: 36, color: _primary)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTipGroup(
                            badge: '建议构图',
                            badgeBg: const Color(0xFFEEF7E6),
                            badgeColor: const Color(0xFF5A9A28),
                            icon: Icons.check_circle_rounded,
                            iconColor: const Color(0xFF6BA832),
                            tips: goodTips,
                          ),
                          const SizedBox(height: 10),
                          _buildTipGroup(
                            badge: '尽量避免',
                            badgeBg: const Color(0xFFFFF0F0),
                            badgeColor: const Color(0xFFE05A5A),
                            icon: Icons.cancel_rounded,
                            iconColor: const Color(0xFFE57373),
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
                            foregroundColor: const Color(0xFF333333),
                            backgroundColor: const Color(0xFFF7F7FA),
                            side: const BorderSide(color: Color(0xFFE6E6EE)),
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
                            backgroundColor: _primary,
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
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('我知道了', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ],
          ),
        ),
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
                  child: Text(tip, style: const TextStyle(fontSize: 11.5, color: Color(0xFF4A4A55), height: 1.35)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
