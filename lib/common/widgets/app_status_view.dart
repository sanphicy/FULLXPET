import 'package:flutter/material.dart';
import 'package:fullxpet/common/theme/app_colors.dart';

enum AppStatusActionStyle { filled, outlined, text }

/// 全站统一空态 / 错误态视图（支持居中展示及配合 RefreshIndicator 的可下拉滚动模式）
class AppStatusView extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final Color? iconColor;
  final bool useIconBadge;
  final String? title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final AppStatusActionStyle actionStyle;
  final Widget? customActions;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  const AppStatusView({
    super.key,
    required this.icon,
    this.iconSize = 56,
    this.iconColor,
    this.useIconBadge = false,
    this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionStyle = AppStatusActionStyle.outlined,
    this.customActions,
    this.scrollable = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
  });

  Widget _buildIcon() {
    if (useIconBadge) {
      return Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), shape: BoxShape.circle),
        child: Icon(icon, size: 32, color: iconColor ?? AppColors.primary),
      );
    }
    return Icon(icon, size: iconSize, color: iconColor ?? Colors.grey.shade300);
  }

  Widget? _buildActionButton() {
    if (customActions != null) return customActions;
    if (actionLabel == null || actionLabel!.isEmpty || onAction == null) return null;

    switch (actionStyle) {
      case AppStatusActionStyle.filled:
        if (actionIcon != null) {
          return ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            ),
            onPressed: onAction,
            icon: Icon(actionIcon, size: 18),
            label: Text(actionLabel!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          );
        }
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 11),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
          onPressed: onAction,
          child: Text(actionLabel!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        );
      case AppStatusActionStyle.outlined:
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: onAction,
          child: Text(actionLabel!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        );
      case AppStatusActionStyle.text:
        return TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel!,
            style: const TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600),
          ),
        );
    }
  }

  Widget _buildContent() {
    final actionWidget = _buildActionButton();
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(),
          if (title != null && title!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              title!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
            ),
          ],
          if (message != null && message!.isNotEmpty) ...[
            SizedBox(height: (title != null && title!.isNotEmpty) ? 6 : 12),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: AppColors.textHint, height: 1.5),
            ),
          ],
          if (actionWidget != null) ...[const SizedBox(height: 18), actionWidget],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = Center(child: _buildContent());
    if (!scrollable) return content;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: content,
          ),
        );
      },
    );
  }
}
