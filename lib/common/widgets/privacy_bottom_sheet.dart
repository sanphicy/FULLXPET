import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/gestures.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/routes/app_router.dart';

class PrivacyBottomSheet {
  /// 弹出全局统一的隐私合规确认底窗
  static Future<bool> show(BuildContext context, Color primaryColor) async {
    final s = S.of(context)!;
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      isDismissible: false, // 强制用户必须点击按钮做出选择
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.privacySheetTitle,
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: const Color(0xFF333333)),
                ),
                SizedBox(height: 16.h),
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 13.sp, color: const Color(0xFF666666), height: 1.6),
                    children: [
                      TextSpan(text: s.privacyWelcome),
                      TextSpan(
                        text: s.userAgreement,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            context.push(
                              AppRoutes.webView,
                              extra: {
                                'title': s.userAgreementTitle,
                                'url': AppConstants.userAgreementUrl,
                              },
                            );
                          },
                      ),
                      TextSpan(text: s.andText),
                      TextSpan(
                        text: s.privacyPolicy,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            context.push(
                              AppRoutes.webView,
                              extra: {
                                'title': s.privacyPolicyTitle,
                                'url': AppConstants.privacyPolicyUrl,
                              },
                            );
                          },
                      ),
                      TextSpan(text: s.privacySuffix),
                    ],
                  ),
                ),
                SizedBox(height: 30.h),
                Row(
                  children: [
                    // 左侧弱化按钮：不同意
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: const Color(0xFF999999), width: 1.w),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                          ),
                          child: Text(
                            s.disagree,
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: const Color(0xFF666666),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    // 右侧强调按钮：同意并继续
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
                          ),
                          child: Text(
                            s.agreeAndContinue,
                            style: TextStyle(fontSize: 16.sp, color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return result ?? false;
  }
}
