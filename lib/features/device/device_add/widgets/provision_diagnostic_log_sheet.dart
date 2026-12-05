import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../device_add_provider.dart';

class ProvisionDiagnosticLogSheet {
  static void show(BuildContext context, {required DeviceAddProvider provider}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
      builder: (_) =>
          ChangeNotifierProvider<DeviceAddProvider>.value(value: provider, child: const _ProvisionDiagnosticLogBody()),
    );
  }
}

class _ProvisionDiagnosticLogBody extends StatelessWidget {
  const _ProvisionDiagnosticLogBody();

  static const Color _primaryPurple = Color(0xFF917CEE);

  @override
  Widget build(BuildContext context) {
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
            SizedBox(height: 10.h),
            Container(
              width: 38.w,
              height: 4.h,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2.r)),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 10.h, 10.w, 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "配网原始日志（${logs.length}）",
                      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700, color: const Color(0xFF333333)),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: logs.isEmpty
                        ? null
                        : () async {
                            final text = logs.reversed.join('\n');
                            await Clipboard.setData(ClipboardData(text: text));
                            if (context.mounted) {
                              context.showAppToast(message: '已复制全部原始日志', type: AppToastType.success);
                            }
                          },
                    icon: const Icon(Icons.copy_rounded, size: 15),
                    label: Text("复制", style: TextStyle(fontSize: 12.5.sp)),
                    style: TextButton.styleFrom(
                      foregroundColor: _primaryPurple,
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  TextButton(
                    onPressed: logs.isEmpty ? null : () => provider.clearLogs(),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey.shade600,
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text("清空", style: TextStyle(fontSize: 12.5.sp)),
                  ),
                  IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: logs.isEmpty
                  ? const Center(
                      child: Text("暂无日志", style: TextStyle(color: Colors.grey)),
                    )
                  : SelectionArea(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        padding: EdgeInsets.all(14.w),
                        itemCount: logs.length,
                        itemBuilder: (_, index) {
                          final rawLog = logs[index];
                          Color textColor = const Color(0xFF444444);
                          if (rawLog.contains('❌')) {
                            textColor = Colors.redAccent;
                          } else if (rawLog.contains('🟢')) {
                            textColor = _primaryPurple;
                          }
                          return Padding(
                            padding: EdgeInsets.only(bottom: 6.h),
                            child: Text(
                              rawLog,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                height: 1.4,
                                fontFamily: 'monospace',
                                color: textColor,
                              ),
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
