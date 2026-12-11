import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fullxpet/common/l10n/app_localizations.dart';
import 'package:fullxpet/common/widgets/app_dialogs.dart';
import 'package:fullxpet/common/widgets/responsive_layout.dart';
import 'package:fullxpet/features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart';

class TimerModePage extends StatefulWidget {
  const TimerModePage({super.key});

  @override
  State<TimerModePage> createState() => _TimerModePageState();
}

class _TimerModePageState extends State<TimerModePage> {
  static const Color _primaryPurple = Color(0xFF917CEE);
  static const Color _bgColor = Color(0xFFF6F7F9);
  static const Color _textColor = Color(0xFF333333);
  static const Color _subTextColor = Color(0xFF999999);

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
          data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: _primaryPurple)),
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
      if (success) {
        setState(() => _hasChanges = false);
        context.showAppToast(message: s.saveTimersSuccess, type: AppToastType.success);
        context.pop();
      } else {
        context.showAppToast(message: s.saveTimersFailed, type: AppToastType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final vm = context.read<LitterBoxViewModel>();

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          s.timerSchedule,
          style: const TextStyle(color: _textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textColor, size: 20),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _isSaving ? null : () => _saveToDevice(vm, s),
              child: _isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(color: _primaryPurple, strokeWidth: 2),
                    )
                  : Text(
                      s.save,
                      style: const TextStyle(color: _primaryPurple, fontSize: 16, fontWeight: FontWeight.bold),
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
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.access_time_rounded, size: 64, color: Color(0xFFDCDCDC)),
                            const SizedBox(height: 16),
                            Text(s.noTimerRecord, style: const TextStyle(fontSize: 14, color: _subTextColor)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: _localTimers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final timeStr = _localTimers[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.02),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _primaryPurple.withValues(alpha: 0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.alarm, color: _primaryPurple, size: 20),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      timeStr,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: _textColor,
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Color(0xFFF37474), size: 22),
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
                      backgroundColor: _primaryPurple,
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
