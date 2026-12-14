import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_bottom_sheet.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../device_add_provider.dart';

class ProvisionDiagnosticLogSheet {
  static Future<void> show(BuildContext context, {required DeviceAddProvider provider}) {
    return AppBottomSheet.show<void>(
      context,
      showDragHandle: false,
      builder: (_) =>
          ChangeNotifierProvider<DeviceAddProvider>.value(value: provider, child: const _ProvisionDiagnosticLogBody()),
    );
  }
}

class _ProvisionDiagnosticLogBody extends StatelessWidget {
  const _ProvisionDiagnosticLogBody();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.88,
      minChildSize: 0.35,
      builder: (_, scrollCtrl) {
        final provider = context.watch<DeviceAddProvider>();
        final logs = provider.provisionLogs;

        return Column(
          children: [
            AppBottomSheet.buildDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.provisionLogTitle(logs.length),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textMain),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: logs.isEmpty
                        ? null
                        : () async {
                            final text = logs.reversed.join('\n');
                            await Clipboard.setData(ClipboardData(text: text));
                            if (context.mounted) {
                              context.showAppToast(message: s.logCopied, type: AppToastType.success);
                            }
                          },
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: Text(s.copy, style: const TextStyle(fontSize: 12.5)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  TextButton(
                    onPressed: logs.isEmpty ? null : () => provider.clearLogs(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(s.clear, style: const TextStyle(fontSize: 12.5)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.divider),
            Expanded(
              child: logs.isEmpty
                  ? Center(
                      child: Text(s.emptyLogs, style: const TextStyle(color: AppColors.textHint)),
                    )
                  : SelectionArea(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.all(14),
                        itemCount: logs.length,
                        itemBuilder: (_, index) {
                          final rawLog = logs[index];
                          Color textColor = AppColors.textSecondary;
                          if (rawLog.contains('❌')) {
                            textColor = AppColors.dangerBright;
                          } else if (rawLog.contains('🟢')) {
                            textColor = AppColors.primary;
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              rawLog,
                              style: TextStyle(fontSize: 11.5, height: 1.4, fontFamily: 'monospace', color: textColor),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
