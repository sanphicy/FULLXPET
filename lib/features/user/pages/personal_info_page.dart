import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/models/user_dto.dart';
import 'package:fullxpet/common/providers/user_provider.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_avatar.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_image_picker_sheet.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/user/viewmodels/user_view_model.dart';
import 'package:fullxpet/features/user/widgets/delete_account_dialog.dart';

class PersonalInfoPage extends StatelessWidget {
  const PersonalInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserViewModel(),
      child: const _PersonalInfoView(),
    );
  }
}

class _PersonalInfoView extends StatelessWidget {
  const _PersonalInfoView();

  Future<void> _handleEditNickname(
    BuildContext context,
    UserViewModel vm,
    String currentNickname,
    S s,
  ) async {
    final newName = await context.showAppInputDialog(
      title: s.editNickname,
      initialValue: currentNickname,
      hintText: s.enterNewNickname,
      confirmText: s.confirm,
    );
    if (!context.mounted ||
        newName == null ||
        newName.isEmpty ||
        newName == currentNickname)
      return;

    final success = await vm.updateNickname(newName);
    if (success && context.mounted) {
      context.showAppToast(
        message: s.nicknameUpdated,
        type: AppToastType.success,
      );
    }
  }

  Future<void> _handleUploadAvatar(
    BuildContext context,
    UserViewModel vm,
    ImageSource source,
    S s,
  ) async {
    final success = await vm.uploadAvatar(source);
    if (success && context.mounted) {
      context.showAppToast(
        message: s.operationSuccess,
        type: AppToastType.success,
      );
    }
  }

  Future<void> _showImagePicker(
    BuildContext context,
    UserViewModel vm,
    S s,
  ) async {
    final source = await AppImagePickerSheet.show(context);
    if (source == null || !context.mounted) return;
    await _handleUploadAvatar(context, vm, source, s);
  }

  void _handleDeleteAccount(
    BuildContext context,
    UserViewModel vm,
    String account,
  ) {
    if (account.isEmpty) {
      context.showAppToast(
        message: S.of(context)!.accountNotAvailable,
        type: AppToastType.warning,
      );
      return;
    }
    DeleteAccountDialog.show(context, vm: vm, account: account);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.watch<UserViewModel>();
    final user = context.select<UserProvider, UserDto>((p) => p.user);

    final String displayAccount = user.account.isNotEmpty
        ? user.account
        : s.notBound;

    String accountLabel = s.accountLabel;
    if (displayAccount.contains('@')) {
      accountLabel = s.emailLabel;
    } else if (RegExp(r'^\+?[0-9]+$').hasMatch(displayAccount)) {
      accountLabel = s.phoneLabel;
    }

    return Scaffold(
      backgroundColor: AppColors.cardBg,
      appBar: AppCommonAppBar(
        title: s.personalInfo,
        backgroundColor: AppColors.cardBg,
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 500,
          child: Stack(
            children: [
              CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        children: [
                          // 1. 头像
                          _buildListItem(
                            title: s.avatar,
                            showArrow: true,
                            onTap: () => _showImagePicker(context, vm, s),
                            trailing: AppAvatar(
                              avatarUrl: user.avatarUrl,
                              radius: 22,
                            ),
                          ),
                          const Divider(
                            height: 1,
                            color: AppColors.dividerLight,
                          ),

                          // 2. 昵称
                          _buildListItem(
                            title: s.nickname,
                            trailingText: user.nickname,
                            showArrow: true,
                            onTap: () => _handleEditNickname(
                              context,
                              vm,
                              user.nickname,
                              s,
                            ),
                          ),
                          const Divider(
                            height: 1,
                            color: AppColors.dividerLight,
                          ),

                          // 3. 账号
                          _buildListItem(
                            title: accountLabel,
                            trailingText: displayAccount,
                            showArrow: false,
                          ),
                          const Divider(
                            height: 1,
                            color: AppColors.dividerLight,
                          ),

                          // 高度充足时将底部按钮推至视口底部；小屏或大字体放大时保留最小间距并可纵向滚动
                          const SizedBox(height: 24),
                          const Spacer(),

                          // 4. 注销账号
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.danger,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () => _handleDeleteAccount(
                                context,
                                vm,
                                user.account,
                              ),
                              child: Text(
                                s.deleteAccount,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // 5. 退出登录
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                final bool? confirm = await context
                                    .showAppDialog(
                                      title: s.logout,
                                      content: s.logoutConfirm,
                                      confirmText: s.confirm,
                                      cancelText: s.cancel,
                                    );
                                if (confirm == true && context.mounted) {
                                  await context.read<UserProvider>().logout();
                                }
                              },
                              child: Text(
                                s.logout,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (vm.isLoading)
                Container(
                  color: Colors.black.withValues(alpha: 0.2),
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListItem({
    required String title,
    Widget? trailing,
    String? trailingText,
    bool showArrow = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textMain,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (trailing != null) trailing,
            if (trailingText != null)
              Expanded(
                child: Text(
                  trailingText,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (showArrow) ...[
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.textDisabled,
                size: 14,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
