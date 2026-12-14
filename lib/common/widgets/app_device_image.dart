import 'package:flutter/material.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/skeleton_box.dart';

/// 全站统一设备缩略图组件（支持网络加载呼吸占位、本地兜底图与中性硬件图标兜底）
class AppDeviceImage extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;
  final double borderRadius;
  final BoxFit fit;
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final IconData placeholderIcon;
  final Color? placeholderColor;
  final double? placeholderIconSize;
  final String? fallbackAsset;

  const AppDeviceImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
    this.fit = BoxFit.contain,
    this.backgroundColor,
    this.padding,
    this.placeholderIcon = Icons.devices_other_rounded,
    this.placeholderColor,
    this.placeholderIconSize,
    this.fallbackAsset,
  });

  Widget _buildIconPlaceholder() {
    final double iconSize = placeholderIconSize ?? ((width < height ? width : height) * 0.48);
    return Icon(placeholderIcon, size: iconSize, color: placeholderColor ?? AppColors.textMuted);
  }

  Widget _buildFallback() {
    final asset = fallbackAsset?.trim() ?? '';
    if (asset.isNotEmpty) {
      return Image.asset(asset, fit: fit, errorBuilder: (_, __, ___) => _buildIconPlaceholder());
    }
    return _buildIconPlaceholder();
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final bool hasNetUrl = url.startsWith('http://') || url.startsWith('https://');
    final radius = BorderRadius.circular(borderRadius);

    final Widget inner = hasNetUrl
        ? Image.network(
            url,
            fit: fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return SkeletonPulse(
                child: SkeletonBox(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: (borderRadius - 4).clamp(4.0, borderRadius),
                ),
              );
            },
            errorBuilder: (_, __, ___) => _buildFallback(),
          )
        : _buildFallback();

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(color: backgroundColor ?? AppColors.pageBg, borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: inner,
    );
  }
}
