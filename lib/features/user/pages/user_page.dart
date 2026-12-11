import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/config/app_constants.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_theme.dart';
import 'package:fullxpet/common/widgets/app_avatar.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/common/providers/locale_provider.dart';
import 'package:fullxpet/common/providers/user_provider.dart';
import 'package:fullxpet/features/pet/pet_provider.dart';
import 'package:fullxpet/routes/app_router.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PetProvider>().fetchPets();
      }
    });
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _appVersion = info.version);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final localeProvider = context.watch<LocaleProvider>();
    const Color primaryPurple = AppTheme.primaryPurple;
    const Color textColor = Color(0xFF333333);
    const Color subTextColor = Color(0xFF666666);
    const Color bgColor = Color(0xFFF9F9FC);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 600,
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. 用户信息头部
                Selector<UserProvider, (String, String, String)>(
                  selector: (_, vm) => (vm.user.avatarUrl, vm.user.nickname, vm.user.userId),
                  builder: (context, data, _) {
                    final avatarUrl = data.$1;
                    final userName = data.$2;
                    final userId = data.$3;
                    return Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            AppAvatar(avatarUrl: avatarUrl, radius: 32),
                            Positioned(
                              bottom: -4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: primaryPurple,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  s.user,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName.isNotEmpty ? userName : s.user,
                                style: const TextStyle(fontSize: 18, color: textColor, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'ID: $userId',
                                style: const TextStyle(fontSize: 12, color: subTextColor),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, color: subTextColor, size: 24),
                          onPressed: () {
                            context.push(AppRoutes.personalInfo);
                          },
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),

                // 2. 宠物管理功能卡片
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Selector<PetProvider, int>(
                    selector: (_, petVm) => petVm.pets.length,
                    builder: (context, petCount, _) {
                      return _buildListTile(
                        Icons.pets_rounded,
                        const Color(0xFFF39191),
                        s.petArchive,
                        trailingText: petCount > 0 ? s.petCountLabel(petCount) : s.notAdded,
                        onTap: () => context.push(AppRoutes.petList),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // 3. 协议与版本卡片
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        Icons.language,
                        const Color(0xFF3B9EBA),
                        s.language,
                        trailingText: _languageLabel(localeProvider.overrideLocale, s),
                        onTap: () => _showLanguagePicker(context, localeProvider),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        Icons.privacy_tip_outlined,
                        primaryPurple,
                        s.privacyPolicy,
                        onTap: () {
                          context.push(
                            AppRoutes.webView,
                            extra: {'title': s.privacyPolicy, 'url': AppConstants.privacyPolicyUrl},
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildListTile(
                        Icons.description_outlined,
                        const Color(0xFFEE7C8C),
                        s.userAgreement,
                        onTap: () {
                          context.push(
                            AppRoutes.webView,
                            extra: {'title': s.userAgreement, 'url': AppConstants.userAgreementUrl},
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildListTile(
                        Icons.info_outline,
                        const Color(0xFF5C7CEE),
                        s.appVersion,
                        trailingText: _appVersion,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 4. 反馈与关于卡片
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildListTile(
                        Icons.lightbulb_outline,
                        const Color(0xFF3B9EBA),
                        s.feedback,
                        onTap: () => context.push(AppRoutes.feedback),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        Icons.info_outline,
                        const Color(0xFF5C7CEE),
                        s.aboutUs,
                        onTap: () => context.push(AppRoutes.aboutUs),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(IconData icon, Color iconColor, String title, {String? trailingText, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: Color(0xFF333333), fontWeight: FontWeight.w500),
              ),
            ),
            if (trailingText != null && trailingText.isNotEmpty) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(
                  trailingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF999999)),
                ),
              ),
            ],
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey, size: 14),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 0.5, indent: 52, color: Color(0xFFF0EFF5));
  }

  String _languageLabel(Locale? locale, S s) {
    if (locale == null) return s.followSystem;
    return locale.languageCode == 'zh' ? s.simplifiedChinese : s.english;
  }

  void _showLanguagePicker(BuildContext context, LocaleProvider localeProvider) {
    final s = S.of(context)!;
    final current = localeProvider.overrideLocale;

    Widget option({required String label, required bool selected, required VoidCallback onTap}) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 15, color: Color(0xFF333333))),
              ),
              if (selected) const Icon(Icons.check_rounded, color: AppTheme.primaryPurple, size: 20),
            ],
          ),
        ),
      );
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Text(
                s.language,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
              ),
              const SizedBox(height: 8),
              option(
                label: s.followSystem,
                selected: current == null,
                onTap: () {
                  localeProvider.setLocale(null);
                  Navigator.pop(ctx);
                },
              ),
              option(
                label: s.simplifiedChinese,
                selected: current?.languageCode == 'zh',
                onTap: () {
                  localeProvider.setLocale(const Locale('zh'));
                  Navigator.pop(ctx);
                },
              ),
              option(
                label: s.english,
                selected: current?.languageCode == 'en',
                onTap: () {
                  localeProvider.setLocale(const Locale('en'));
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
