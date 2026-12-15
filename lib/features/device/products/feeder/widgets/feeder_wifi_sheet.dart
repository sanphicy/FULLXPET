import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederWifiSheet {
  static void show(BuildContext parentContext, FeederViewModel vm) {
    final s = S.of(parentContext)!;
    AppBottomSheet.show<void>(
      parentContext,
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: Consumer<FeederViewModel>(
            builder: (sheetCtx, model, _) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.networkParamsReset,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      s.wifiName,
                      model.wifiSsid.isNotEmpty ? model.wifiSsid : '-',
                    ),
                    _buildInfoRow(s.signalStrength, model.wifiRssi),
                    _buildInfoRow(s.networkChannel, model.wifiChannel),
                    _buildInfoRow(s.hardwareAddress, model.hardwareAddress),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.danger),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(
                          Icons.wifi_off_rounded,
                          color: AppColors.danger,
                          size: 18,
                        ),
                        label: Text(
                          s.resetDeviceNetwork,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () async {
                          final confirmed = await sheetCtx.showAppDialog(
                            title: s.resetDeviceNetwork,
                            content: s.resetNetworkConfirm,
                            confirmText: s.confirmReset,
                            cancelText: s.cancel,
                            isDangerous: true,
                          );
                          if (confirmed != true) return;
                          if (ctx.mounted) Navigator.pop(ctx);

                          final ok = await model.resetWifi();
                          if (ok && parentContext.mounted) {
                            parentContext.showAppToast(
                              message: s.resetWifiSuccess,
                              type: AppToastType.success,
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  static Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxLabelWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth * 0.55
              : 160;
          return Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxLabelWidth),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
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
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMain,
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
