import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/routes/app_router.dart';

/// 全站统一顶部导航栏：统一返回图标、Material 3 零滚动泛色、标题防溢出与 canPop() 安全兜底
class AppCommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool centerTitle;
  final bool showBack;
  final bool hideBackIfCantPop;
  final bool backEnabled;
  final VoidCallback? onBack;
  final String fallbackRoute;
  final Widget? leading;
  final double? leadingWidth;
  final List<Widget>? actions;

  const AppCommonAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.backgroundColor = AppColors.cardBg,
    this.foregroundColor = AppColors.textPrimary,
    this.centerTitle = true,
    this.showBack = true,
    this.hideBackIfCantPop = false,
    this.backEnabled = true,
    this.onBack,
    this.fallbackRoute = AppRoutes.home,
    this.leading,
    this.leadingWidth,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  /// 统一安全返回：路由栈可退则返回上一页，否则跳转至兜底路由
  static void popOrFallback(BuildContext context, {String fallbackRoute = AppRoutes.home}) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;
    if (!showBack) return null;
    if (hideBackIfCantPop && !context.canPop()) return null;

    return IconButton(
      icon: Icon(Icons.arrow_back_ios_new_rounded, color: foregroundColor, size: 20),
      onPressed: backEnabled ? (onBack ?? () => popOrFallback(context, fallbackRoute: fallbackRoute)) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget? resolvedTitle =
        titleWidget ??
        (title != null
            ? Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: foregroundColor, fontSize: 18, fontWeight: FontWeight.bold),
              )
            : null);

    return AppBar(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leadingWidth: leadingWidth,
      leading: _buildLeading(context),
      title: resolvedTitle,
      actions: actions,
    );
  }
}
