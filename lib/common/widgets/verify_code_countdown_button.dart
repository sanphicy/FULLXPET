import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';

/// 验证码倒计时按钮样式变体
enum VerifyCodeButtonStyle {
  /// 紫底胶囊按钮（用于注册页、找回密码页）
  filled,

  /// 文本按钮（用于注销账号弹窗等紧凑容器）
  text,
}

/// 外部控制验证码倒计时重置的轻量控制器（如切换手机/邮箱 Tab 时重置）
class VerifyCodeCountdownController {
  VoidCallback? _onReset;

  void _attach(VoidCallback onReset) {
    _onReset = onReset;
  }

  void _detach(VoidCallback onReset) {
    if (_onReset == onReset) {
      _onReset = null;
    }
  }

  /// 立即清空倒计时并中止在途发送回调的倒计时触发
  void reset() {
    _onReset?.call();
  }
}

/// 全站统一验证码倒计时按钮
/// 内部封装发送中 Loading、倒计时定时器、生命周期清理及切 Tab 重置防竞态逻辑
class VerifyCodeCountdownButton extends StatefulWidget {
  /// 触发发送验证码的异步回调：返回 > 0 的冷却秒数则自动启动倒计时，返回 <= 0 则不启动
  final Future<int> Function() onSendCode;

  /// 可选外部控制器（支持切换模式时重置倒计时）
  final VerifyCodeCountdownController? controller;

  /// 按钮视觉样式
  final VerifyCodeButtonStyle style;

  /// 外部整体禁用开关（如表单提交中禁用发送）
  final bool enabled;

  /// 自定义默认按钮文案（为空时默认取 S.of(context)!.sendCode）
  final String? label;

  const VerifyCodeCountdownButton({
    super.key,
    required this.onSendCode,
    this.controller,
    this.style = VerifyCodeButtonStyle.filled,
    this.enabled = true,
    this.label,
  });

  @override
  State<VerifyCodeCountdownButton> createState() => _VerifyCodeCountdownButtonState();
}

class _VerifyCodeCountdownButtonState extends State<VerifyCodeCountdownButton> {
  Timer? _timer;
  int _countdown = 0;
  bool _isSending = false;
  int _requestSeq = 0;

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(_reset);
  }

  @override
  void didUpdateWidget(covariant VerifyCodeCountdownButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(_reset);
      widget.controller?._attach(_reset);
    }
  }

  @override
  void dispose() {
    widget.controller?._detach(_reset);
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _timer?.cancel();
    setState(() => _countdown = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
        setState(() => _countdown = 0);
      }
    });
  }

  void _reset() {
    _requestSeq++;
    _timer?.cancel();
    _timer = null;
    if (!mounted) return;
    if (_countdown != 0 || _isSending) {
      setState(() {
        _countdown = 0;
        _isSending = false;
      });
    }
  }

  Future<void> _handlePressed() async {
    if (!widget.enabled || _countdown > 0 || _isSending) return;

    final int seq = ++_requestSeq;
    setState(() => _isSending = true);

    int cooldown = 0;
    try {
      cooldown = await widget.onSendCode();
    } finally {
      if (mounted && seq == _requestSeq) {
        setState(() => _isSending = false);
      }
    }

    if (!mounted || seq != _requestSeq) return;
    if (cooldown > 0) {
      _startCountdown(cooldown);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = !widget.enabled || _countdown > 0 || _isSending;
    final String buttonText = _countdown > 0 ? '${_countdown}s' : (widget.label ?? S.of(context)!.sendCode);

    if (widget.style == VerifyCodeButtonStyle.text) {
      return TextButton(
        onPressed: isDisabled ? null : _handlePressed,
        child: _isSending
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              )
            : Text(
                buttonText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: _countdown > 0 ? AppColors.textHint : AppColors.primary,
                ),
              ),
      );
    }

    return SizedBox(
      height: 32,
      child: ElevatedButton(
        onPressed: isDisabled ? null : _handlePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: AppColors.border,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: _isSending
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                buttonText,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }
}
