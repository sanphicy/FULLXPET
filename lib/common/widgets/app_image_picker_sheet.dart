import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';

/// 全站统一「从相册选择 / 拍照」底部选图弹窗
class AppImagePickerSheet {
  static Future<ImageSource?> show(BuildContext context) {
    final s = S.of(context)!;
    FocusManager.instance.primaryFocus?.unfocus();

    return AppBottomSheet.show<ImageSource>(
      context,
      builder: (ctx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppTheme.primaryPurple),
              title: Text(s.chooseFromGallery, style: const TextStyle(fontSize: 15, color: Color(0xFF333333))),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const Divider(height: 1, indent: 56, color: Color(0xFFF0EFF5)),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppTheme.primaryPurple),
              title: Text(s.takePhoto, style: const TextStyle(fontSize: 15, color: Color(0xFF333333))),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
