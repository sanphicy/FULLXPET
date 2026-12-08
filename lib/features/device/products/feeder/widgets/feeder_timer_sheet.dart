import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import '../viewmodels/feeder_viewmodel.dart';

class FeederTimerSheet {
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF888888);

  /// 单次定时出粮时间段排期弹窗
  static void show(BuildContext context, FeederViewModel vm) {
    final s = S.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: Consumer<FeederViewModel>(
            builder: (sheetCtx, model, _) {
              final range = model.singleTimerRange;

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.feedingTimerRange,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textColor),
                          ),
                          if (range == null)
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline_rounded, color: _primaryPurple, size: 26),
                              onPressed: () => _pickAndSaveTime(sheetCtx, model, currentRange: null),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (range == null)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 36),
                          child: Text(s.noTimerPlan, style: TextStyle(fontSize: 13, color: _subTextColor)),
                        )
                      else
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: _primaryPurple.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.schedule_rounded, color: _primaryPurple, size: 20),
                          ),
                          title: Text(
                            '${range.start}  至  ${range.end}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _textColor),
                          ),
                          subtitle: Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(s.timerDesc, style: TextStyle(fontSize: 12, color: _subTextColor)),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, color: Colors.grey, size: 22),
                                onPressed: () => _pickAndSaveTime(sheetCtx, model, currentRange: range),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                                onPressed: () async {
                                  await model.removeTimerRange();
                                  if (!sheetCtx.mounted) return;
                                },
                              ),
                            ],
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

  static TimeOfDay _parseTimeOrDefault(String? hhmm, TimeOfDay fallback) {
    if (hhmm == null || !hhmm.contains(':')) return fallback;
    final parts = hhmm.split(':');
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return fallback;
    return TimeOfDay(hour: h, minute: m);
  }

  static Future<void> _pickAndSaveTime(
    BuildContext sheetContext,
    FeederViewModel vm, {
    required FeederTimeRange? currentRange,
  }) async {
    final s = S.of(sheetContext)!;
    final startPicked = await showTimePicker(
      context: sheetContext,
      initialTime: _parseTimeOrDefault(currentRange?.start, const TimeOfDay(hour: 8, minute: 0)),
      helpText: s.selectFeedStartTime,
    );
    if (startPicked == null || !sheetContext.mounted) return;

    final endPicked = await showTimePicker(
      context: sheetContext,
      initialTime: _parseTimeOrDefault(currentRange?.end, const TimeOfDay(hour: 22, minute: 0)),
      helpText: s.selectFeedEndTime,
    );
    if (endPicked == null || !sheetContext.mounted) return;

    final startStr = "${startPicked.hour.toString().padLeft(2, '0')}:${startPicked.minute.toString().padLeft(2, '0')}";
    final endStr = "${endPicked.hour.toString().padLeft(2, '0')}:${endPicked.minute.toString().padLeft(2, '0')}";

    await vm.setSingleTimerRange(startStr, endStr);
    if (!sheetContext.mounted) return;
  }
}
