import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fullxpet/core/services/nav_service.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';

enum AppToastType { success, error, warning, info }

enum AppToastPosition { top, center, bottom }

const String _kToastLogoAsset = 'assets/images/logo.png';
const Color _kDialogPrimaryColor = Color(0xFF917CEE);
const Color _kDialogDangerColor = Color(0xFFF37474);
const Color _kDialogTitleColor = Color(0xFF222222);
const Color _kDialogContentColor = Color(0xFF555555);
const Color _kDialogCancelColor = Color(0xFF888888);

OverlayEntry? _toastEntry;
ValueNotifier<bool>? _toastVisible;
Timer? _toastTimer;

void _clearToast() {
  _toastTimer?.cancel();
  _toastTimer = null;
  try {
    _toastEntry?.remove();
  } catch (_) {}
  _toastEntry = null;
  _toastVisible?.dispose();
  _toastVisible = null;
}

void _showToastOnOverlay(
  OverlayState overlay, {
  required String message,
  required AppToastType type,
  AppToastPosition position = AppToastPosition.bottom,
  Duration duration = const Duration(seconds: 2),
}) {
  final dotColor = switch (type) {
    AppToastType.success => const Color(0xFF8CC152),
    AppToastType.error => const Color(0xFFE56B6F),
    AppToastType.warning => const Color(0xFFE6A23C),
    AppToastType.info => _kDialogPrimaryColor,
  };

  _clearToast();

  final visible = ValueNotifier<bool>(false);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) {
      final kb = MediaQuery.viewInsetsOf(ctx).bottom;
      final (alignment, padding) = switch (position) {
        AppToastPosition.top => (Alignment.topCenter, const EdgeInsets.fromLTRB(24, kToolbarHeight + 12, 24, 0)),
        AppToastPosition.center => (Alignment.center, const EdgeInsets.symmetric(horizontal: 28)),
        AppToastPosition.bottom => (Alignment.bottomCenter, EdgeInsets.fromLTRB(24, 0, 24, 84 + kb)),
      };

      return SafeArea(
        child: IgnorePointer(
          child: Align(
            alignment: alignment,
            child: Padding(
              padding: padding,
              child: ValueListenableBuilder<bool>(
                valueListenable: visible,
                builder: (_, show, child) =>
                    AnimatedOpacity(opacity: show ? 1 : 0, duration: const Duration(milliseconds: 180), child: child),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.black.withValues(alpha: 0.05), width: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.asset(
                                _kToastLogoAsset,
                                width: 18,
                                height: 18,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                                ),
                              ),
                            ),
                            Positioned(
                              right: -2,
                              bottom: -2,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.2),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            message,
                            style: const TextStyle(
                              color: Color(0xFF333333),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  try {
    overlay.insert(entry);
  } catch (_) {
    visible.dispose();
    return;
  }

  _toastEntry = entry;
  _toastVisible = visible;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (identical(_toastEntry, entry)) visible.value = true;
  });

  _toastTimer = Timer(duration, () {
    if (!identical(_toastEntry, entry)) return;
    visible.value = false;
    _toastTimer = Timer(const Duration(milliseconds: 200), () {
      if (identical(_toastEntry, entry)) _clearToast();
    });
  });
}

/// 供非 UI 层（如 BaseProvider）无 BuildContext 触发全局轻提示
void showGlobalAppToast({
  required String message,
  required AppToastType type,
  AppToastPosition position = AppToastPosition.bottom,
  Duration duration = const Duration(seconds: 2),
}) {
  final overlay = NavService.rootNavigatorKey.currentState?.overlay;
  if (overlay == null) return;
  _showToastOnOverlay(overlay, message: message, type: type, position: position, duration: duration);
}

/// 全站统一单行文本输入弹窗（用于修改昵称、重命名设备、重命名录音等场景）
class AppInputDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String? hintText;
  final String? confirmText;
  final String? cancelText;
  final int? maxLength;
  final bool showCounter;

  const AppInputDialog({
    super.key,
    required this.title,
    this.initialValue = '',
    this.hintText,
    this.confirmText,
    this.cancelText,
    this.maxLength,
    this.showCounter = false,
  });

  static Future<String?> show(
    BuildContext context, {
    required String title,
    String initialValue = '',
    String? hintText,
    String? confirmText,
    String? cancelText,
    int? maxLength,
    bool showCounter = false,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => AppInputDialog(
        title: title,
        initialValue: initialValue,
        hintText: hintText,
        confirmText: confirmText,
        cancelText: cancelText,
        maxLength: maxLength,
        showCounter: showCounter,
      ),
    );
  }

  @override
  State<AppInputDialog> createState() => _AppInputDialogState();
}

class _AppInputDialogState extends State<AppInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final confirmLabel = widget.confirmText ?? s.confirm;
    final cancelLabel = widget.cancelText ?? s.cancel;

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _kDialogTitleColor),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        style: const TextStyle(fontSize: 14.5, color: Color(0xFF333333)),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 14),
          counterText: widget.showCounter ? null : '',
          filled: true,
          fillColor: const Color(0xFFF6F7F9),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusManager.instance.primaryFocus?.unfocus();
            Navigator.of(context).pop();
          },
          child: Text(cancelLabel, style: const TextStyle(color: _kDialogCancelColor, fontSize: 14)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _kDialogPrimaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _submit,
          child: Text(confirmLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}

extension AppDialogExtension on BuildContext {
  /// 全站统一确认/告知弹窗（支持危险红操作样式、单按钮告知模式与自定义标题/正文）
  Future<bool?> showAppDialog({
    String? title,
    Widget? titleWidget,
    String? content,
    Widget? contentWidget,
    String? confirmText,
    String? cancelText,
    bool showCancel = true,
    bool isDangerous = false,
    bool barrierDismissible = true,
  }) {
    final s = S.of(this)!;
    final confirmLabel = confirmText ?? s.confirm;
    final cancelLabel = cancelText ?? s.cancel;
    final confirmBg = isDangerous ? _kDialogDangerColor : _kDialogPrimaryColor;

    return showDialog<bool>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title:
            titleWidget ??
            (title != null
                ? Text(
                    title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: _kDialogTitleColor),
                  )
                : null),
        content:
            contentWidget ??
            (content != null
                ? Text(content, style: const TextStyle(fontSize: 14, color: _kDialogContentColor, height: 1.5))
                : null),
        actions: showCancel
            ? [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(cancelLabel, style: const TextStyle(color: _kDialogCancelColor, fontSize: 14)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: confirmBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(confirmLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ),
              ]
            : [
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: confirmBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(confirmLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
      ),
    );
  }

  /// 全站统一单行文本输入弹窗快捷入口
  Future<String?> showAppInputDialog({
    required String title,
    String initialValue = '',
    String? hintText,
    String? confirmText,
    String? cancelText,
    int? maxLength,
    bool showCounter = false,
  }) {
    return AppInputDialog.show(
      this,
      title: title,
      initialValue: initialValue,
      hintText: hintText,
      confirmText: confirmText,
      cancelText: cancelText,
      maxLength: maxLength,
      showCounter: showCounter,
    );
  }

  void showAppToast({
    required String message,
    required AppToastType type,
    AppToastPosition position = AppToastPosition.bottom,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = Overlay.maybeOf(this, rootOverlay: true) ?? NavService.rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;
    _showToastOnOverlay(overlay, message: message, type: type, position: position, duration: duration);
  }
}
