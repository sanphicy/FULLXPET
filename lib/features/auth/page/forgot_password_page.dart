import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/models/country_dto.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/auth/viewmodels/forgot_password_view_model.dart';
import 'package:fullxpet/features/auth/widgets/auth_tab_bar.dart';
import 'package:fullxpet/features/auth/widgets/auth_underlined_field.dart';
import 'package:fullxpet/features/auth/widgets/country_picker_sheet.dart';
import 'package:fullxpet/routes/app_router.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int _tabIndex = 0;
  final TextEditingController _accountCtrl = TextEditingController();
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmPasswordCtrl = TextEditingController();
  final ValueNotifier<bool> _isSubmitting = ValueNotifier(false);
  final ValueNotifier<bool> _isSendingCode = ValueNotifier(false);
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  int _countdown = 0;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _accountCtrl.addListener(_onAccountChanged);
  }

  void _onAccountChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _accountCtrl.removeListener(_onAccountChanged);
    _accountCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _isSubmitting.dispose();
    _isSendingCode.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown(int seconds) {
    _countdownTimer?.cancel();
    setState(() => _countdown = seconds);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        setState(() => _countdown = 0);
        timer.cancel();
      }
    });
  }

  void _resetCountdown() {
    _countdownTimer?.cancel();
    if (_countdown != 0 && mounted) {
      setState(() => _countdown = 0);
    }
  }

  Future<void> _handleResetPassword(ForgotPasswordViewModel viewModel, S s) async {
    final account = _accountCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    final pwd = _passwordCtrl.text.trim();
    final confirmPwd = _confirmPasswordCtrl.text.trim();

    if (account.isEmpty || code.isEmpty || pwd.isEmpty || confirmPwd.isEmpty) {
      context.showAppToast(message: s.emptyAccountOrPassword, type: AppToastType.warning);
      return;
    }

    final isPhoneMode = _tabIndex == 0;
    if (isPhoneMode) {
      final bool isPhone = RegExp(r'^\d{5,15}$').hasMatch(account);
      if (!isPhone) {
        context.showAppToast(message: s.invalidAccountFormat, type: AppToastType.warning);
        return;
      }
    } else {
      final bool isEmail = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(account);
      if (!isEmail) {
        context.showAppToast(message: s.invalidAccountFormat, type: AppToastType.warning);
        return;
      }
    }

    if (pwd != confirmPwd) {
      context.showAppToast(message: s.passwordMismatch, type: AppToastType.warning);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    _isSubmitting.value = true;

    final success = await viewModel.resetPassword(
      account: account,
      newPassword: pwd,
      code: code,
      isPhoneMode: isPhoneMode,
    );
    if (!mounted) return;
    _isSubmitting.value = false;

    if (success) {
      context.showAppToast(message: s.resetPasswordSuccess, type: AppToastType.success);
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final viewModel = context.read<ForgotPasswordViewModel>();
    final isPhoneMode = _tabIndex == 0;

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: const AppCommonAppBar(backgroundColor: AppColors.cardBg, fallbackRoute: AppRoutes.login),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 420,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    s.forgotPassword,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textMain),
                  ),
                ),
                const SizedBox(height: 20),

                // 手机号 / 邮箱 切换 Tab
                AuthTabBar(
                  selectedIndex: _tabIndex,
                  onTabChanged: (index) {
                    if (_tabIndex != index) {
                      setState(() {
                        _tabIndex = index;
                        _accountCtrl.clear();
                      });
                      _resetCountdown();
                    }
                  },
                ),
                const SizedBox(height: 24),

                // 统一国家选择行（手机模式带区号，邮箱模式带国家名）
                Selector<ForgotPasswordViewModel, CountryDto?>(
                  selector: (_, vm) => vm.currentCountry,
                  builder: (context, currentCountry, _) {
                    final String displayLabel = currentCountry != null
                        ? (isPhoneMode
                              ? '${currentCountry.name} (${currentCountry.phoneCountryCode})'
                              : currentCountry.name)
                        : s.selectCountry;

                    return GestureDetector(
                      onTap: () async {
                        final country = await CountryPickerSheet.show(context);
                        if (country != null && mounted) {
                          viewModel.switchCountry(country);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.public_outlined, color: AppColors.textMain, size: 20),
                                const SizedBox(width: 10),
                                Text(displayLabel, style: const TextStyle(color: AppColors.textMain, fontSize: 15)),
                              ],
                            ),
                            const Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 14),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                // 账号输入框
                AuthUnderlinedField(
                  controller: _accountCtrl,
                  hintText: isPhoneMode ? s.phoneLogin : s.emailLogin,
                  keyboardType: isPhoneMode ? TextInputType.phone : TextInputType.emailAddress,
                  trailing: _accountCtrl.text.isNotEmpty
                      ? GestureDetector(
                          onTap: () => setState(() => _accountCtrl.clear()),
                          child: const SizedBox(
                            width: 24,
                            height: 24,
                            child: Icon(Icons.cancel, color: AppColors.textDisabled, size: 18),
                          ),
                        )
                      : null,
                ),

                // 验证码输入框
                AuthUnderlinedField(
                  controller: _codeCtrl,
                  hintText: s.enterCode,
                  icon: Icons.verified_user_outlined,
                  keyboardType: TextInputType.number,
                  trailing: ValueListenableBuilder<bool>(
                    valueListenable: _isSendingCode,
                    builder: (context, isSending, child) {
                      return SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: (_countdown > 0 || isSending)
                              ? null
                              : () async {
                                  final target = _accountCtrl.text.trim();
                                  if (target.isEmpty) {
                                    context.showAppToast(
                                      message: isPhoneMode ? s.phoneLogin : s.emailLogin,
                                      type: AppToastType.warning,
                                    );
                                    return;
                                  }
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  _isSendingCode.value = true;
                                  final cooldown = await viewModel.sendVerifyCode(target, isPhoneMode);
                                  if (!mounted) return;
                                  _isSendingCode.value = false;
                                  if (cooldown > 0) {
                                    _startCountdown(cooldown);
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            disabledBackgroundColor: AppColors.border,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: isSending
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  _countdown > 0 ? '${_countdown}s' : s.sendCode,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
                ),

                // 新密码输入框
                AuthUnderlinedField(
                  controller: _passwordCtrl,
                  hintText: s.newPasswordHint,
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureText: _obscurePassword,
                  onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
                ),

                // 确认新密码输入框
                AuthUnderlinedField(
                  controller: _confirmPasswordCtrl,
                  hintText: s.confirmPasswordHint,
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureText: _obscureConfirmPassword,
                  onToggleObscure: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
                const SizedBox(height: 32),

                // 提交按钮
                ValueListenableBuilder<bool>(
                  valueListenable: _isSubmitting,
                  builder: (context, isSubmitting, child) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : () => _handleResetPassword(viewModel, s),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          elevation: 0,
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(s.confirm, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                Center(
                  child: TextButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: Text(
                      s.rememberPasswordGoLogin,
                      style: const TextStyle(color: AppColors.textHint, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
