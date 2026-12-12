import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederWifiSheet {
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF888888);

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
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textColor),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(s.wifiName, model.wifiSsid.isNotEmpty ? model.wifiSsid : '-'),
                    _buildInfoRow(s.signalStrength, model.wifiRssi),
                    _buildInfoRow(s.networkChannel, model.wifiChannel),
                    _buildInfoRow(s.hardwareAddress, model.hardwareAddress),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.redAccent),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.wifi_off_rounded, color: Colors.redAccent, size: 18),
                        label: Text(
                          s.resetDeviceNetwork,
                          style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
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
                            parentContext.showAppToast(message: s.resetWifiSuccess, type: AppToastType.success);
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: _subTextColor)),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: _textColor),
          ),
        ],
      ),
    );
  }
}
