import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederWifiSheet {
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF888888);

  static void show(BuildContext parentContext, FeederViewModel vm) {
    final s = S.of(parentContext)!;
    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: Consumer<FeederViewModel>(
            builder: (sheetCtx, model, _) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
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
                            final confirmed = await showDialog<bool>(
                              context: sheetCtx,
                              builder: (dialogCtx) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: Text(
                                  s.resetDeviceNetwork,
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                                content: Text(
                                  s.resetNetworkConfirm,
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF555555), height: 1.4),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogCtx, false),
                                    child: Text(s.cancel, style: const TextStyle(color: Colors.grey)),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(dialogCtx, true),
                                    child: Text(
                                      s.confirmReset,
                                      style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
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
