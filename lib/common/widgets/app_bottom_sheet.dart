import 'package:flutter/material.dart';

/// 全站统一底部弹窗容器：统一顶部 24px 圆角、拖拽指示条、SafeArea 与高度约束
class AppBottomSheet {
  static const double kTopRadius = 24.0;
  static const Color kDragHandleColor = Color(0xFFE0E0E8);

  /// 统一底部弹窗顶部圆角形状
  static const ShapeBorder sheetShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(kTopRadius)),
  );

  /// 统一顶部拖拽指示条（可供 DraggableScrollableSheet 等自定义滚动底窗直接复用）
  static Widget buildDragHandle({EdgeInsetsGeometry padding = const EdgeInsets.only(top: 10, bottom: 4)}) {
    return Padding(
      padding: padding,
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(color: kDragHandleColor, borderRadius: BorderRadius.circular(2)),
        ),
      ),
    );
  }

  /// 弹出统一样式的底部弹窗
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
    Color backgroundColor = Colors.white,
  }) {
    final double? maxHeight = maxHeightFactor != null ? MediaQuery.of(context).size.height * maxHeightFactor : null;

    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor,
      shape: sheetShape,
      clipBehavior: Clip.antiAlias,
      constraints: maxHeight != null ? BoxConstraints(maxHeight: maxHeight) : null,
      builder: (ctx) {
        Widget content = builder(ctx);
        if (showDragHandle) {
          content = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              buildDragHandle(),
              Flexible(child: content),
            ],
          );
        }
        if (useSafeArea) {
          content = SafeArea(top: false, child: content);
        }
        if (adjustForKeyboard) {
          content = Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: content,
          );
        }
        return content;
      },
    );
  }
}
