import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fullxpet/common/theme/app_colors.dart';

/// 全站统一底部弹窗容器
/// 布局层级契约：系统顶部安全区 -> 键盘抬升外边距 -> 高度上限/固定高度约束 -> 底部安全区 -> 拖拽条与业务内容
class AppBottomSheet {
  static const double kTopRadius = 24.0;
  static const Color kDragHandleColor = AppColors.dragHandle;

  /// 统一底部弹窗顶部圆角形状
  static const ShapeBorder sheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(kTopRadius)),
  );

  /// 统一顶部拖拽指示条（可供 DraggableScrollableSheet 等自定义滚动底窗直接复用）
  static Widget buildDragHandle({
    EdgeInsetsGeometry padding = const EdgeInsets.only(top: 10, bottom: 4),
  }) {
    return Padding(
      padding: padding,
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: kDragHandleColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  /// 弹出统一样式的底部弹窗
  /// - [maxHeightFactor]：最大高度占屏比（内容少时自适应收缩，超出时内部滚动）
  /// - [heightFactor]：稳定固定高度占屏比（用于带搜索过滤的列表底窗，避免搜索时高度跳动）
  /// - [adjustForKeyboard]：弹出软键盘时自动抬升，并自动压缩可用高度防止溢出屏幕顶部
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isScrollControlled = true,
    bool useRootNavigator = false,
    bool isDismissible = true,
    bool enableDrag = true,
    bool showDragHandle = true,
    bool useSafeArea = true,
    bool adjustForKeyboard = false,
    double? maxHeightFactor,
    double? heightFactor,
    Color backgroundColor = AppColors.cardBg,
  }) {
    assert(
      maxHeightFactor == null || heightFactor == null,
      'maxHeightFactor 与 heightFactor 不能同时指定',
    );

    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor,
      shape: sheetShape,
      clipBehavior: Clip.antiAlias,
      builder: (ctx) {
        final mq = MediaQuery.of(ctx);
        final double keyboardHeight = adjustForKeyboard
            ? mq.viewInsets.bottom
            : 0.0;
        // showModalBottomSheet(useSafeArea: true) 会将子级 padding.top 置 0，需回退取 viewPadding.top 扣除真实状态栏高度
        final double topInset = math.max(mq.padding.top, mq.viewPadding.top);
        final double safeAvailableHeight = math.max(
          0.0,
          mq.size.height - topInset - keyboardHeight,
        );

        Widget content = builder(ctx);
        if (showDragHandle) {
          content = Column(
            mainAxisSize: heightFactor != null
                ? MainAxisSize.max
                : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildDragHandle(),
              heightFactor != null
                  ? Expanded(child: content)
                  : Flexible(child: content),
            ],
          );
        }

        if (useSafeArea) {
          content = SafeArea(
            top: false,
            bottom: keyboardHeight == 0,
            child: content,
          );
        }

        if (heightFactor != null) {
          final double targetHeight = math.min(
            mq.size.height * heightFactor,
            safeAvailableHeight,
          );
          content = SizedBox(height: targetHeight, child: content);
        } else if (maxHeightFactor != null) {
          final double targetMaxHeight = math.min(
            mq.size.height * maxHeightFactor,
            safeAvailableHeight,
          );
          content = ConstrainedBox(
            constraints: BoxConstraints(maxHeight: targetMaxHeight),
            child: content,
          );
        } else if (adjustForKeyboard && safeAvailableHeight > 0) {
          content = ConstrainedBox(
            constraints: BoxConstraints(maxHeight: safeAvailableHeight),
            child: content,
          );
        }

        if (keyboardHeight > 0) {
          content = Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: content,
          );
        }

        return content;
      },
    );
  }
}
