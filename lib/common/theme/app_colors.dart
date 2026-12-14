import 'package:flutter/material.dart';

/// 全站统一色板（收敛重复硬编码颜色与语义状态色）
class AppColors {
  AppColors._();

  // ==================== 品牌主色 ====================
  static const Color primary = Color(0xFF917CEE);
  static const Color primaryLight = Color(0xFFF3F0FF);
  static const Color primarySoft = Color(0xFFF6F4FD);
  static const Color primaryBorder = Color(0xFFD4CCF7);

  // ==================== 页面与表面背景 ====================
  static const Color pageBg = Color(0xFFF9F9FC);
  static const Color cardBg = Colors.white;
  static const Color surfaceGray = Color(0xFFF7F7FA);
  static const Color inputBg = Color(0xFFF5F5F9);
  static const Color pillGray = Color(0xFFF0EFF5);
  static const Color disabledBg = Color(0xFFEDEDF2);
  static const Color wheelSheetBg = Color(0xFFF6F6F6);

  // ==================== 边框与分割线 ====================
  static const Color divider = Color(0xFFF0EFF5);
  static const Color dividerLight = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE5E5EC);
  static const Color borderLight = Color(0xFFEDEEF4);
  static const Color dragHandle = Color(0xFFE0E0E8);

  // ==================== 文本层级 ====================
  static const Color textPrimary = Color(0xFF222222);
  static const Color textMain = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textMuted = Color(0xFF8C8C96);
  static const Color textHint = Color(0xFF999999);
  static const Color textDisabled = Color(0xFFBBBBBB);

  // ==================== 状态语义色 ====================
  static const Color online = Color(0xFF8CC152);
  static const Color onlineBg = Color(0xFFEFF8E6);

  static const Color success = Color(0xFF2E9E6B);
  static const Color successBg = Color(0xFFEDF8F2);
  static const Color successDark = Color(0xFF6BA832);
  static const Color successBgSoft = Color(0xFFEEF7E6);

  static const Color offline = Color(0xFFF39191);
  static const Color danger = Color(0xFFF37474);
  static const Color dangerBright = Color(0xFFFF5A5F);
  static const Color dangerBg = Color(0xFFFFEFEF);
  static const Color dangerBgSoft = Color(0xFFFEF2F2);
  static const Color dangerBorder = Color(0xFFFECACA);

  static const Color warning = Color(0xFFE68A2E);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color warningText = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFFF4E5);
  static const Color warningBgSoft = Color(0xFFFFF7ED);
  static const Color warningBorder = Color(0xFFFED7AA);

  // ==================== 阴影与功能图标点缀 ====================
  static const Color shadow = Color(0xFF181828);
  static const Color accentTeal = Color(0xFF3B9EBA);
  static const Color accentBlue = Color(0xFF5C7CEE);
  static const Color accentPink = Color(0xFFEE7C8C);
  static const Color accentPeach = Color(0xFFEEA27C);
}
