import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/routes/app_router.dart';

class PrivacyBottomSheet {
  /// 弹出全局统一的隐私合规确认底窗
  static Future<bool> show(BuildContext context, Color primaryColor) async {
    final s = S.of(context)!;
    final result = await AppBottomSheet.show<bool>(
      context,
      isDismissible: false, // 强制用户必须点击按钮做出选择
      enableDrag: false,
      showDragHandle: false,
      builder: (ctx) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.privacySheetTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain),
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6),
                  children: [
                    TextSpan(text: s.privacyWelcome),
                    TextSpan(
                      text: s.userAgreement,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          context.push(
                            AppRoutes.webView,
                            extra: {'title': s.userAgreementTitle, 'url': AppConstants.userAgreementUrl},
                          );
                        },
                    ),
                    TextSpan(text: s.andText),
                    TextSpan(
                      text: s.privacyPolicy,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textMain),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          context.push(
                            AppRoutes.webView,
                            extra: {'title': s.privacyPolicyTitle, 'url': AppConstants.privacyPolicyUrl},
                          );
                        },
                    ),
                    TextSpan(text: s.privacySuffix),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  // 左侧弱化按钮：不同意
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.textHint, width: 1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        child: Text(
                          s.disagree,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // 右侧强调按钮：同意并继续
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        ),
                        child: Text(
                          s.agreeAndContinue,
                          style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    return result ?? false;
  }
}
