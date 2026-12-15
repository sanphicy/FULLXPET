import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class WifiInfoPage extends StatelessWidget {
  const WifiInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final provider = context.read<LitterBoxViewModel>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.wifiInfoTitle,
        backgroundColor: AppColors.pageBg,
        foregroundColor: AppColors.textMain,
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 540,
          child: CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                sliver: SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      const Icon(
                        Icons.wifi_rounded,
                        size: 72,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                      Selector<LitterBoxViewModel, bool>(
                        selector: (_, vm) => vm.isNetworkGood,
                        builder: (context, isGood, _) {
                          return Text(
                            isGood ? s.networkGood : s.networkUnstable,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMain,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 36),

                      // Wi-Fi 详细参数卡片（局部监听）
                      AppCard(
                        borderRadius: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child:
                            Selector<
                              LitterBoxViewModel,
                              (String, String, String, String)
                            >(
                              selector: (_, vm) => (
                                vm.wifiSsid,
                                vm.wifiRssi,
                                vm.wifiIp,
                                vm.wifiMac,
                              ),
                              builder: (context, info, _) {
                                return Column(
                                  children: [
                                    _buildInfoRow(
                                      s.wlanName,
                                      info.$1.isNotEmpty ? info.$1 : '-',
                                    ),
                                    _buildInfoRow(
                                      s.wlanStrength,
                                      info.$2.isNotEmpty ? info.$2 : '-',
                                    ),
                                    _buildInfoRow(
                                      s.ipAddress,
                                      info.$3.isNotEmpty ? info.$3 : '-',
                                    ),
                                    _buildInfoRow(
                                      s.macAddress,
                                      info.$4.isNotEmpty ? info.$4 : '-',
                                      isLast: true,
                                    ),
                                  ],
                                );
                              },
                            ),
                      ),

                      // 高度充足时将底部按钮推至视口底部；小屏或大字体放大时保留最小间距并可纵向滚动
                      const SizedBox(height: 24),
                      const Spacer(),

                      // 重置 Wi-Fi 按钮（局部监听 Loading）
                      Selector<LitterBoxViewModel, bool>(
                        selector: (_, vm) => vm.isLoading,
                        builder: (context, isLoading, _) {
                          return SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                elevation: 0,
                              ),
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      final ok = await provider.resetWifi();
                                      if (ok && context.mounted) {
                                        context.showAppToast(
                                          message: s.resetWifiSuccess,
                                          type: AppToastType.info,
                                        );
                                      }
                                    },
                              child: isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      s.resetWifi,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxLabelWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth * 0.6
              : 180;
          return Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxLabelWidth),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textHint,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMain,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
