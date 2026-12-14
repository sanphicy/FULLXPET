import 'package:flutter/material.dart';
import 'package:fullxpet/common/theme/app_colors.dart';

/// 全站统一白底圆角卡片容器（统一圆角、轻阴影、可选边框与点击反馈）
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final bool showShadow;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.backgroundColor = AppColors.cardBg,
    this.borderColor,
    this.borderWidth = 1,
    this.showShadow = true,
    this.boxShadow,
    this.onTap,
  });

  static List<BoxShadow> get defaultShadow => [
    BoxShadow(color: AppColors.shadow.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
  ];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final Widget content = padding != null ? Padding(padding: padding!, child: child) : child;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
        border: borderColor != null ? Border.all(color: borderColor!, width: borderWidth) : null,
        boxShadow: boxShadow ?? (showShadow ? defaultShadow : null),
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(borderRadius: radius, onTap: onTap, child: content),
            )
          : content,
    );
  }
}
