import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fullxpet/common/theme/app_colors.dart';

class AppTheme {
  /// 保留历史常量别名，指向统一色板主色
  static const Color primaryPurple = AppColors.primary;

  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cardBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cardBg,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 20),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // Android: 状态栏黑色图标/文字
          statusBarBrightness: Brightness.light, // iOS: 状态栏黑色图标/文字
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.cardBg,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
