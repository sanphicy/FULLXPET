import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/theme/app_colors.dart';
import 'package:fullxpet/common/widgets/app_card.dart';
import 'package:fullxpet/common/widgets/app_common_app_bar.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/app_status_view.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class TimerModePage extends StatefulWidget {
  const TimerModePage({super.key});

  @override
  State<TimerModePage> createState() => _TimerModePageState();
}

class _TimerModePageState extends State<TimerModePage> {
  late StringList _localTimers;
  bool _hasChanges = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _localTimers = List.from(context.read<LitterBoxViewModel>().timerList);
  }

  Future<void> _pickAndAddTime(S s) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
      helpText: s.selectExecutionTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: AppColors.primary)),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      final formattedTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';

      if (_localTimers.contains(formattedTime)) {
        context.showAppToast(message: s.timerAlreadyExists, type: AppToastType.warning);
        return;
      }

      setState(() {
        _localTimers.add(formattedTime);
        _localTimers.sort();
        _hasChanges = true;
      });
    }
  }

  void _deleteTimer(int index) {
    setState(() {
      _localTimers.removeAt(index);
      _hasChanges = true;
    });
  }

  Future<void> _saveToDevice(LitterBoxViewModel vm, S s) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final bool success = await vm.submitTimers(_localTimers);

    if (mounted) {
      setState(() => _isSaving = false);
      // 失败时由 LitterBoxViewModel 通过 setError 精准提示（如设备离线），页面层不重复覆写
      if (success) {
        setState(() => _hasChanges = false);
        context.showAppToast(message: s.saveTimersSuccess, type: AppToastType.success);
        AppCommonAppBar.popOrFallback(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.read<LitterBoxViewModel>();

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppCommonAppBar(
        title: s.timerSchedule,
        backgroundColor: AppColors.cardBg,
        foregroundColor: AppColors.textMain,
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _isSaving ? null : () => _saveToDevice(vm, s),
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                    )
                  : Text(
                      s.save,
                      style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveFormContainer(
          maxWidth: 600,
          child: Column(
            children: [
              Expanded(
                child: _localTimers.isEmpty
                    ? AppStatusView(
                        icon: Icons.access_time_rounded,
                        iconSize: 64,
                        iconColor: AppColors.dragHandle,
                        message: s.noTimerRecord,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: _localTimers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final timeStr = _localTimers[index];
                          return AppCard(
                            borderRadius: 16,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.alarm, color: AppColors.primary, size: 20),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      timeStr,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textMain,
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 22),
                                  onPressed: () => _deleteTimer(index),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 10, 32, 24),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      elevation: 0,
                    ),
                    onPressed: () => _pickAndAddTime(s),
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                    label: Text(s.addTimer, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
